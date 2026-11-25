#!/usr/bin/env python3
"""Build db/oltp.duckdb from the AdventureWorks OLTP bcp dump.

The archive Microsoft ships contains two halves that fit together:
  * instawdb.sql - the real T-SQL DDL for all 71 tables, plus one BULK INSERT
    per table telling us which csv file it came from and which separators bcp
    used.
  * 69 csv files - one per populated table.

We use the DDL as the source of truth for column names, order and types, and
the BULK INSERT statements as the source of truth for file + delimiter, so
nothing is guessed from a data sample.

Two zones are produced:
  raw  - one flat, all-VARCHAR copy of every table, exactly as landed.
  <source schema>.<table> - typed tables under the original schema names
                            (Person, HumanResources, Production, Purchasing,
                            Sales) so the database reads like the tutorials.

Run with `make oltp`. Verified output is printed at the end.
"""

from __future__ import annotations

import argparse
import csv
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "data" / "raw" / "csv"
BUILD = ROOT / "data" / "raw" / ".build"
OUT = ROOT / "db" / "oltp.duckdb"

# ---------------------------------------------------------------- type mapping

SIMPLE_TYPES = {
    "int": "INTEGER",
    "bigint": "BIGINT",
    "smallint": "SMALLINT",
    "tinyint": "SMALLINT",
    "bit": "BOOLEAN",
    "money": "DECIMAL(19,4)",
    "smallmoney": "DECIMAL(10,4)",
    "datetime": "TIMESTAMP",
    "datetime2": "TIMESTAMP",
    "smalldatetime": "TIMESTAMP",
    "date": "DATE",
    "time": "TIME",
    "uniqueidentifier": "UUID",
    "xml": "VARCHAR",
    "hierarchyid": "VARCHAR",
    "geography": "VARCHAR",
    "geometry": "VARCHAR",
    "image": "BLOB",
    "varbinary": "BLOB",
    "binary": "BLOB",
    "sql_variant": "VARCHAR",
    "sysname": "VARCHAR",
}
TEXT_TYPES = {"nvarchar", "nchar", "varchar", "char", "text", "ntext"}

# Computed columns arrive as text in the csv with no type to read off the DDL,
# so the handful that matter are typed by hand. Anything not listed here lands
# as VARCHAR and is reported at the end of the build.
COMPUTED_TYPES = {
    ("Sales", "SalesOrderHeader", "TotalDue"): "DECIMAL(19,4)",
    ("Sales", "SalesOrderHeader", "SalesOrderNumber"): "VARCHAR",
    ("Sales", "SalesOrderDetail", "LineTotal"): "DECIMAL(19,4)",
    ("Purchasing", "PurchaseOrderHeader", "TotalDue"): "DECIMAL(19,4)",
    ("Purchasing", "PurchaseOrderDetail", "LineTotal"): "DECIMAL(19,4)",
    ("Purchasing", "PurchaseOrderDetail", "StockedQty"): "INTEGER",
    ("Production", "WorkOrder", "StockedQty"): "INTEGER",
    ("Production", "Document", "DocumentLevel"): "INTEGER",
    ("HumanResources", "Employee", "OrganizationLevel"): "INTEGER",
    ("Sales", "Customer", "AccountNumber"): "VARCHAR",
}

# Columns bcp cannot export. None exist in this sample, but the guard keeps the
# column lists aligned with the csv files if Microsoft rebuilds the archive.
NEVER_EXPORTED = {"rowversion", "timestamp"}


def map_type(base: str, args: str | None) -> str:
    b = base.lower()
    if b in ("numeric", "decimal"):
        return f"DECIMAL({args.replace(' ', '')})" if args else "DECIMAL(18,0)"
    if b in TEXT_TYPES:
        return "VARCHAR"
    return SIMPLE_TYPES.get(b, "VARCHAR")


def q(name: str) -> str:
    return '"' + name.replace('"', '""') + '"'


# ------------------------------------------------------------------- ddl parse


def parse_catalog(text: str) -> tuple[list[dict], dict[str, dict], list[dict], list[dict]]:
    """Return (tables, loads, primary_keys, foreign_keys)."""
    # Strip line comments only for the statements we parse. The dump uses no
    # string literal containing '--' inside DDL, so this is safe here.
    ddl = "\n".join(line.split("--")[0] for line in text.replace("\r\n", "\n").split("\n"))

    udt: dict[str, tuple[str, str | None]] = {}
    for m in re.finditer(
        r"CREATE TYPE\s+\[(\w+)\]\s+FROM\s+\[?(\w+)\]?\s*(?:\(([^)]*)\))?", ddl, re.I
    ):
        udt[m.group(1)] = (m.group(2).lower(), m.group(3))

    tables: list[dict] = []
    for m in re.finditer(r"CREATE TABLE \[(\w+)\]\.\[(\w+)\]\((.*?)\n\)", ddl, re.S):
        schema, table, body = m.group(1), m.group(2), m.group(3)
        cols: list[dict] = []
        for line in body.split("\n"):
            line = line.strip().rstrip(",")
            if not line:
                continue
            if re.match(r"(CONSTRAINT|PRIMARY|UNIQUE|FOREIGN|CHECK)\b", line, re.I):
                continue
            cm = re.match(r"\[(\w+)\]\s+(\[?\w+\]?)\s*(?:\(([^)]*)\))?(.*)$", line)
            if not cm:
                continue
            name, typ, args, rest = cm.group(1), cm.group(2).strip("[]"), cm.group(3), cm.group(4)
            computed = typ.upper() == "AS" or re.match(r"\s*AS\b", rest, re.I) is not None
            if typ.lower() in NEVER_EXPORTED:
                continue
            if computed:
                duck = COMPUTED_TYPES.get((schema, table, name), "VARCHAR")
            else:
                base, udt_args = udt.get(typ, (typ, None))
                duck = map_type(base, udt_args or args)
            cols.append({"name": name, "duck": duck, "sql_type": typ, "computed": computed})
        if cols:
            tables.append({"schema": schema, "table": table, "cols": cols})

    loads: dict[str, dict] = {}
    for m in re.finditer(
        r"BULK INSERT \[(\w+)\]\.\[(\w+)\]\s*FROM\s+'[^']*?(\w+\.csv)'([^;]*);", ddl, re.I | re.S
    ):
        schema, table, fname, rest = m.group(1), m.group(2), m.group(3), m.group(4)
        ft = re.search(r"FIELDTERMINATOR\s*=\s*'([^']*)'", rest)
        sep = ft.group(1).encode().decode("unicode_escape") if ft else "\t"
        loads[f"{schema}.{table}"] = {"file": fname, "sep": sep}

    # One ALTER TABLE can add several constraints, comma separated, so parse the
    # statement body rather than anchoring on each constraint line.
    pks: list[dict] = []
    fks: list[dict] = []
    for stmt in re.finditer(r"ALTER TABLE \[(\w+)\]\.\[(\w+)\]([^;]*);", ddl, re.I | re.S):
        schema, table, body = stmt.group(1), stmt.group(2), stmt.group(3)
        for pk in re.finditer(
            r"CONSTRAINT \[(\w+)\]\s+PRIMARY KEY(?:\s+(?:NON)?CLUSTERED)?\s*\((.*?)\)",
            body,
            re.I | re.S,
        ):
            pks.append(
                {
                    "schema": schema,
                    "table": table,
                    "name": pk.group(1),
                    "columns": re.findall(r"\[(\w+)\]", pk.group(2)),
                }
            )
        for fk in re.finditer(
            r"CONSTRAINT \[(\w+)\]\s+FOREIGN KEY\s*\((.*?)\)\s*REFERENCES\s+"
            r"\[(\w+)\]\.\[(\w+)\]\s*\((.*?)\)",
            body,
            re.I | re.S,
        ):
            fks.append(
                {
                    "schema": schema,
                    "table": table,
                    "name": fk.group(1),
                    "columns": re.findall(r"\[(\w+)\]", fk.group(2)),
                    "ref_schema": fk.group(3),
                    "ref_table": fk.group(4),
                    "ref_columns": re.findall(r"\[(\w+)\]", fk.group(5)),
                }
            )

    return tables, loads, pks, fks


# --------------------------------------------------------- csv normalisation


def read_records(path: Path, sep: str, ncols: int, first_col_is_int: bool) -> list[list[str]]:
    """Split a bcp file into records, dealing with the three encodings in use."""
    text = path.read_bytes().decode("utf-8", errors="replace").replace("\r\n", "\n")

    if sep == "+|":
        # Row terminator is '&|' plus a newline; fields are '+|' separated.
        # Used for tables whose text/XML columns contain tabs and newlines.
        records = []
        for chunk in text.split("&|\n"):
            chunk = chunk.rstrip("\n")
            if not chunk.strip():
                continue
            if chunk.endswith("&"):
                chunk = chunk[:-1]
            records.append(chunk.split("+|"))
        return records

    lines = text.split("\n")
    if lines and lines[-1] == "":
        lines.pop()

    if all(len(line.split("\t")) == ncols for line in lines):
        return [line.split("\t") for line in lines]

    # A field contains a literal newline, so a record spans several lines.
    # Every such table starts with an integer surrogate key, which is enough to
    # find where a new record begins.
    if not first_col_is_int:
        raise SystemExit(f"{path.name}: multi-line records but first column is not an integer key")

    records: list[list[str]] = []
    for line in lines:
        if re.match(r"^\d+\t", line):
            records.append([line])
        elif records:
            records[-1].append(line)
        else:
            raise SystemExit(f"{path.name}: leading continuation line")

    return [_reassemble(rec, ncols, path) for rec in records]


def _reassemble(rec: list[str], ncols: int, path: Path) -> list[str]:
    """Rebuild one record that spans several physical lines.

    The multiline field is the last one that starts on the first physical line:
    everything before it is complete, and the final physical line holds the tail
    of that field followed by the remaining columns.
    """
    if len(rec) == 1:
        parts = rec[0].split("\t")
        if len(parts) != ncols:
            raise SystemExit(f"{path.name}: {len(parts)} fields, expected {ncols}")
        return parts

    head_parts = rec[0].split("\t")
    last_parts = rec[-1].split("\t")
    tail_count = ncols - len(head_parts)  # columns strictly after the multiline one
    tail = last_parts[1:] if tail_count else []
    if len(tail) != tail_count:
        raise SystemExit(
            f"{path.name}: cannot reassemble record starting {rec[0][:40]!r} "
            f"(tail {len(tail)}, expected {tail_count})"
        )
    middle = "\n".join([head_parts[-1], *rec[1:-1], last_parts[0]])
    out = [*head_parts[:-1], middle, *tail]
    if len(out) != ncols:
        raise SystemExit(f"{path.name}: rebuilt {len(out)} fields, expected {ncols}")
    return out


def normalise(path: Path, sep: str, ncols: int, first_col_is_int: bool, dst: Path) -> int:
    records = read_records(path, sep, ncols, first_col_is_int)
    for i, rec in enumerate(records, 1):
        if len(rec) != ncols:
            raise SystemExit(
                f"{path.name}: record {i} has {len(rec)} fields, expected {ncols}: {rec[:3]}"
            )
    with dst.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter=",", quotechar='"', quoting=csv.QUOTE_MINIMAL, lineterminator="\n")
        w.writerows(records)
    return len(records)


def count_lines(path: Path) -> int:
    with path.open("rb") as f:
        return sum(1 for _ in f)


# ----------------------------------------------------------------- sql build


def build_sql(tables: list[dict], targets: dict[str, dict]) -> str:
    out: list[str] = ["PRAGMA threads=4;", "CREATE SCHEMA IF NOT EXISTS raw;"]
    for schema in sorted({t["schema"] for t in tables}):
        out.append(f"CREATE SCHEMA IF NOT EXISTS {q(schema)};")

    for t in tables:
        key = f"{t['schema']}.{t['table']}"
        target = targets[key]
        flat = f"raw.{q(key.replace('.', '_').lower())}"
        cols = t["cols"]

        out.append(
            f"CREATE TABLE {flat} ({', '.join(q(c['name']) + ' VARCHAR' for c in cols)});"
        )
        struct = "{" + ", ".join(f"'{c['name']}': 'VARCHAR'" for c in cols) + "}"
        if target["normalised"]:
            opts = f"delim=',', quote='\"', escape='\"'"
        else:
            opts = "delim='\\t', quote='', escape=''"
        out.append(
            f"INSERT INTO {flat} SELECT * FROM read_csv('{target['path']}', header=false, "
            f"{opts}, columns={struct});"
        )

        typed = f"{q(t['schema'])}.{q(t['table'])}"
        out.append(
            f"CREATE TABLE {typed} ({', '.join(q(c['name']) + ' ' + c['duck'] for c in cols)});"
        )
        sel = ", ".join(f"TRY_CAST({q(c['name'])} AS {c['duck']})" for c in cols)
        out.append(f"INSERT INTO {typed} SELECT {sel} FROM {flat};")

    return "\n".join(out) + "\n"


def meta_sql(tables, pks, fks, targets) -> str:
    out = ["CREATE SCHEMA IF NOT EXISTS _meta;", "CREATE TABLE _meta.tables ("
           "schema_name VARCHAR, table_name VARCHAR, source_file VARCHAR, rows BIGINT, columns INTEGER);"]
    for t in tables:
        key = f"{t['schema']}.{t['table']}"
        out.append(
            "INSERT INTO _meta.tables SELECT "
            f"'{t['schema']}', '{t['table']}', '{targets[key]['file']}', count(*), {len(t['cols'])} "
            f"FROM {q(t['schema'])}.{q(t['table'])};"
        )

    out.append("CREATE TABLE _meta.columns (schema_name VARCHAR, table_name VARCHAR, "
               "ordinal INTEGER, column_name VARCHAR, data_type VARCHAR, sql_server_type VARCHAR, "
               "is_computed BOOLEAN);")
    for t in tables:
        for i, c in enumerate(t["cols"], 1):
            out.append(
                "INSERT INTO _meta.columns VALUES ("
                f"'{t['schema']}', '{t['table']}', {i}, '{c['name']}', '{c['duck']}', "
                f"'{c['sql_type']}', {str(c['computed']).lower()});"
            )

    out.append("CREATE TABLE _meta.primary_keys (schema_name VARCHAR, table_name VARCHAR, "
               "constraint_name VARCHAR, columns VARCHAR[]);")
    for p in pks:
        cols = "[" + ", ".join(f"'{c}'" for c in p["columns"]) + "]"
        out.append(
            f"INSERT INTO _meta.primary_keys VALUES ('{p['schema']}', '{p['table']}', "
            f"'{p['name']}', {cols});"
        )

    out.append("CREATE TABLE _meta.foreign_keys (schema_name VARCHAR, table_name VARCHAR, "
               "constraint_name VARCHAR, columns VARCHAR[], ref_schema VARCHAR, ref_table VARCHAR, "
               "ref_columns VARCHAR[]);")
    for f in fks:
        cols = "[" + ", ".join(f"'{c}'" for c in f["columns"]) + "]"
        refs = "[" + ", ".join(f"'{c}'" for c in f["ref_columns"]) + "]"
        out.append(
            f"INSERT INTO _meta.foreign_keys VALUES ('{f['schema']}', '{f['table']}', "
            f"'{f['name']}', {cols}, '{f['ref_schema']}', '{f['ref_table']}', {refs});"
        )
    return "\n".join(out) + "\n"


# ------------------------------------------------------------------- verify


def run_query(sql: str) -> list[tuple]:
    res = subprocess.run(
        ["duckdb", "-readonly", str(OUT), "-noheader", "-list", "-separator", "\x1f", "-c", sql],
        capture_output=True,
        text=True,
    )
    if res.returncode != 0:
        raise SystemExit(res.stderr.strip() or "query failed")
    rows = []
    for line in res.stdout.strip().split("\n"):
        if line:
            rows.append(tuple(line.split("\x1f")))
    return rows


def verify(tables: list[dict]) -> int:
    print("\nverification")
    ok = True

    # row counts: raw vs typed
    parts = []
    for t in tables:
        key = f"{t['schema']}.{t['table']}"
        flat = f"raw.{q(key.replace('.', '_').lower())}"
        typed = f"{q(t['schema'])}.{q(t['table'])}"
        parts.append(f"SELECT '{key}', (SELECT count(*) FROM {flat}), (SELECT count(*) FROM {typed})")
    rows = run_query(" UNION ALL ".join(parts))
    bad = [r for r in rows if r[1] != r[2]]
    total = sum(int(r[1]) for r in rows)
    print(f"  row counts          {len(rows)} tables, {total:,} rows, {len(bad)} mismatches")
    for r in bad:
        print(f"    MISMATCH {r[0]}: raw={r[1]} typed={r[2]}")
    ok &= not bad

    # silently dropped values: typed nulls where the source had content
    parts = []
    for t in tables:
        key = f"{t['schema']}.{t['table']}"
        flat = f"raw.{q(key.replace('.', '_').lower())}"
        typed = f"{q(t['schema'])}.{q(t['table'])}"
        for c in t["cols"]:
            if c["duck"] == "VARCHAR":
                continue
            parts.append(
                f"SELECT '{key}', '{c['name']}', "
                f"(SELECT count({q(c['name'])}) FROM {typed}), "
                f"(SELECT count(NULLIF({q(c['name'])}, '')) FROM {flat})"
            )
    rows = run_query(" UNION ALL ".join(parts))
    bad = [r for r in rows if int(r[2]) < int(r[3])]
    print(f"  cast integrity      {len(rows)} non-text columns, {len(bad)} losing values")
    for r in bad:
        print(f"    LOST {r[0]}.{r[1]}: typed={r[2]} source={r[3]}")
    ok &= not bad

    # Computed columns we deliberately left as text are not worth a warning.
    soft = [
        f"{t['schema']}.{t['table']}.{c['name']}"
        for t in tables
        for c in t["cols"]
        if c["computed"] and (t["schema"], t["table"], c["name"]) not in COMPUTED_TYPES
    ]
    if soft:
        print(f"  untyped computed    {len(soft)}: {', '.join(soft)}")

    ctx = run_query(
        "SELECT (SELECT count(DISTINCT schema_name) FROM _meta.tables),"
        "(SELECT count(*) FROM _meta.primary_keys),"
        "(SELECT count(*) FROM _meta.foreign_keys),"
        "(SELECT min(OrderDate) FROM Sales.SalesOrderHeader),"
        "(SELECT max(OrderDate) FROM Sales.SalesOrderHeader),"
        "(SELECT round(sum(TotalDue), 2) FROM Sales.SalesOrderHeader)"
    )[0]
    print(f"  schemas/keys        {ctx[0]} schemas, {ctx[1]} pk, {ctx[2]} fk")
    print(f"  orders              {ctx[3][:10]} .. {ctx[4][:10]}, total due {ctx[5]}")
    print("  status              " + ("OK" if ok else "FAILED"))
    return 0 if ok else 1


# --------------------------------------------------------------------- main


def main() -> int:
    global OUT

    ap = argparse.ArgumentParser()
    ap.add_argument("--src", type=Path, default=SRC)
    ap.add_argument("--out", type=Path, default=OUT)
    ap.add_argument("--keep-build", action="store_true", help="keep normalised csv files")
    args = ap.parse_args()

    OUT = args.out

    if shutil.which("duckdb") is None:
        raise SystemExit("duckdb not found in PATH")
    if not (args.src / "instawdb.sql").exists():
        raise SystemExit(f"{args.src}/instawdb.sql not found, run `make data` first")

    text = (args.src / "instawdb.sql").read_text(encoding="utf-8", errors="replace")
    tables, loads, pks, fks = parse_catalog(text)

    missing = [f"{t['schema']}.{t['table']}" for t in tables
               if f"{t['schema']}.{t['table']}" not in loads]
    tables = [t for t in tables if f"{t['schema']}.{t['table']}" in loads]

    print(f"parse: {len(tables)} tables with data, {len(pks)} primary keys, {len(fks)} foreign keys")
    if missing:
        print(f"parse: skipped, no bulk insert: {', '.join(missing)}")

    if BUILD.exists() and not args.keep_build:
        shutil.rmtree(BUILD)
    BUILD.mkdir(parents=True, exist_ok=True)

    targets: dict[str, dict] = {}
    total_records = 0
    for t in tables:
        key = f"{t['schema']}.{t['table']}"
        load = loads[key]
        path = args.src / load["file"]
        if not path.exists():
            raise SystemExit(f"missing csv for {key}: {path}")
        ncols = len(t["cols"])
        first_int = t["cols"][0]["duck"] in ("INTEGER", "BIGINT", "SMALLINT")

        # Normalise when the raw encoding cannot be read as plain CSV: the
        # '+|' family, or a tab file whose records span lines.
        normalised = load["sep"] != "\t"
        if not normalised:
            with path.open("rb") as f:
                head = [next(f, b"") for _ in range(2000)]
            sample = b"".join(head).decode("utf-8", errors="replace")
            normalised = any(
                len(line.split("\t")) != ncols for line in sample.split("\n")[:-1] if line
            )

        if normalised:
            dst = BUILD / (path.stem + ".csv")
            expected = normalise(path, load["sep"], ncols, first_int, dst)
            targets[key] = {"path": dst, "normalised": True, "file": load["file"], "expected": expected}
        else:
            expected = count_lines(path)
            targets[key] = {"path": path, "normalised": False, "file": load["file"],
                            "expected": expected}
        total_records += expected

    print(f"load: {sum(1 for v in targets.values() if v['normalised'])} files normalised, "
          f"{total_records:,} records expected")

    sql = build_sql(tables, targets) + meta_sql(tables, pks, fks, targets)
    (BUILD / "load.sql").write_text(sql, encoding="utf-8")

    args.out.parent.mkdir(parents=True, exist_ok=True)
    for p in (args.out, Path(str(args.out) + ".wal")):
        if p.exists():
            p.unlink()

    print(f"load: building {args.out.relative_to(ROOT)}")
    with (BUILD / "load.sql").open("rb") as stdin:
        res = subprocess.run(["duckdb", str(args.out), "-bail"], stdin=stdin)
    if res.returncode != 0:
        raise SystemExit("duckdb load failed")

    rc = verify(tables)

    # cross-check the parsed record counts against what actually landed
    rows = run_query(
        "SELECT schema_name || '.' || table_name, rows FROM _meta.tables ORDER BY 1"
    )
    actual = {r[0]: int(r[1]) for r in rows}
    diffs = []
    for t in tables:
        key = f"{t['schema']}.{t['table']}"
        exp = targets[key]["expected"]
        if actual.get(key, -1) != exp:
            diffs.append(f"{key}: expected {exp}, loaded {actual.get(key)}")
    print(f"  source line counts  {len(tables) - len(diffs)} match, {len(diffs)} differ")
    for d in diffs:
        print(f"    {d}")
    if diffs:
        rc = 1

    size = args.out.stat().st_size / 1e6
    print(f"\ndone: {args.out.relative_to(ROOT)} ({size:.1f} MB)")
    return rc


if __name__ == "__main__":
    sys.exit(main())
