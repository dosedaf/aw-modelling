# AdventureWorks OLTP in DuckDB

A faithful local copy of Microsoft's AdventureWorks OLTP sample database, built
straight from the official `bcp` dump, for exploring the raw data before any
dimensional modelling happens.

Everything is rebuilt from the download by two commands. Nothing here is
hand-edited, so the database is disposable.

## Run it

```bash
make data    # download + unpack the official archive (~17 MB, once)
make oltp    # build db/oltp.duckdb
make ui      # DuckDB web UI at http://localhost:4213
```

The UI takes the database write lock while it is open. `./q` detects that and
queries a throwaway copy instead, so both can be used at the same time without
you thinking about it.

`make oltp` takes about 10 seconds, 87 MB on disk. It is idempotent: delete
`db/oltp.duckdb` and run it again to get the identical result.

## What is inside

**Typed zone**, under the original T-SQL schema names, so the sample reads the
way Microsoft documents it:

```sql
select * from Sales.SalesOrderHeader limit 10;
```

```sql
Person             13 tables    19,972 Person / 19,614 Address / 20,777 BusinessEntity
HumanResources      6 tables       290 Employee, department + pay history
Production         25 tables       504 Product, 72,591 WorkOrder, inventory
Purchasing          5 tables    13,426 rows across purchase orders and vendors
Sales              19 tables    31,465 orders, 121,317 order lines, 19,820 Customers
```

**`raw` zone**, one flat all-`VARCHAR` table per source table, named
`schema_table` (`raw.sales_salesorderheader`). This is the landing zone: exactly
the bytes that arrived, before any type conversion. Use it when a cast is
suspect or you want to see what the source really said.

**`_meta`**, the catalog read out of the T-SQL DDL rather than guessed:

```sql
_meta.tables        -- schema, table, source csv, row count, column count
_meta.columns       -- every column with DuckDB type and original SQL Server type
_meta.primary_keys  -- 71 keys
_meta.foreign_keys  -- 90 relationships, including composite ones
```

## Verified on build

`make oltp` checks itself and prints the result. A clean build reports:

```
row counts          68 tables, 759,239 rows, 0 mismatches
cast integrity      359 non-text columns, 0 losing values
schemas/keys        5 schemas, 71 pk, 90 fk
orders              2022-05-30 .. 2025-06-29, total due 123216786.12
source line counts  68 match, 0 differ
status              OK
```

"cast integrity" compares, for every non-text column, the number of non-null
values in the typed table against the number of non-empty values in the raw
table. A difference means a value failed to convert, which would otherwise be a
silent NULL.

## Querying

`./q` runs one read-only query and appends it to `docs/query_log.md`.

```bash
./q "select count(*) from Sales.SalesOrderHeader"
./q --csv "select top 5 * from Production.Product"
./q --json "select 1 as x"
./q -f my_query.sql
./q "select 1" --no-log
```

Read-only is deliberate: exploration cannot damage the database, and rebuilding
only happens through `make oltp`. Logging is on by default because it is the
record of what was asked and answered.

`docs/explore.md` has a starter set of queries, each with the number it
currently returns.

## Requirements

`duckdb` 1.5 or newer, `python3` (stdlib only, no pip installs), `curl`,
`unzip`. The loader shells out to the `duckdb` binary and parses the DDL with
the standard library.

## Notes about this particular source

- The archive is `bcp` output, not clean CSV. 51 tables are tab separated and
  14 use `+|` as the field separator with `&` as the row terminator, because
  their text and XML columns contain tabs and newlines. `Production.ProductReview`
  is tab separated but its comment field spans lines. All three cases are
  normalised before load.
- 9 columns are computed in T-SQL (`TotalDue`, `LineTotal`, `StockedQty`,
  `SalesOrderNumber`, `AccountNumber`, `OrganizationLevel`, `DocumentLevel`)
  and are present in the dump as exported values. They are landed as real
  numbers where the intent is clear, and the mapping lives in `COMPUTED_TYPES`
  at the top of `scripts/build_oltp.py`.
- Empty strings become `NULL` in non-text columns and stay `''` in text
  columns. The source does not distinguish these, so neither do we.
- `varbinary` columns (`Document.Document`, `ProductPhoto`) land as opaque
  blobs. Their bytes are not decoded and are irrelevant for modelling.
- `dbo.AWBuildVersion`, `dbo.ErrorLog` and `dbo.DatabaseLog` are skipped: they
  have no data files and no analytical value.

## Layout

```
data/raw/              download, extracted csv, .build/ normalised files
db/oltp.duckdb         built database
scripts/fetch_data.sh  download + verify + unpack, records sha256 in PIN.txt
scripts/build_oltp.py  parse DDL, normalise csv, build zones, verify
q                      read-only query runner with logging
docs/explore.md        starter queries
docs/query_log.md      append-only query history
```

`data/` and `db/` are gitignored: both are rebuildable from `make data oltp`.
