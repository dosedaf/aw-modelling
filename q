#!/usr/bin/env bash
# Run one read-only query against db/oltp.duckdb and log it.
#
#   ./q "select count(*) from sales.salesorderheader"
#   ./q -f my_query.sql
#   ./q --csv "select top 5 * from production.product" > /tmp/x.csv
#
# Read-only on purpose: exploration must never be able to damage the database.
# Rebuilds go through `make oltp`, which replaces the file from source.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB="$ROOT/db/oltp.duckdb"
LOG="$ROOT/docs/query_log.md"

fatal() { echo "q: $*" >&2; exit 1; }

[[ -f "$DB" ]] || fatal "db/oltp.duckdb not found, run 'make oltp'"
command -v duckdb >/dev/null || fatal "duckdb not in PATH"

fmt="box"
sql=""
file=""
do_log=1

while (( $# )); do
  case "$1" in
    --csv)     fmt=csv ;;
    --json)    fmt=json ;;
    --md)      fmt=markdown ;;
    --no-log)  do_log=0 ;;
    -f|--file) [[ $# -ge 2 ]] || fatal "-f needs a path"; file="$2"; shift ;;
    -h|--help)
      sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    --*)       fatal "unknown option $1" ;;
    *)         [[ -z "$sql" ]] || fatal "give one query or -f, quoting it as a single argument"
               sql="$1" ;;
  esac
  shift
done

[[ -n "$sql" || -n "$file" ]] || fatal "nothing to run, see --help"

target="$DB"
args=(-header)
case "$fmt" in
  box)      args+=(-box) ;;
  csv)      args+=(-csv) ;;
  json)     args+=(-json) ;;
  markdown) args+=(-markdown) ;;
esac
if [[ -n "$file" ]]; then
  [[ -f "$file" ]] || fatal "no such file: $file"
  args+=(-f "$file")
  shown="$(cat "$file")"
else
  args+=(-c "$sql")
  shown="$sql"
fi

run() { "${DUCKDB:-duckdb}" -readonly "$target" "${args[@]}" 2>&1; }

start=$(date +%s%3N)
out="$(run)"
status=$?

# The DuckDB UI holds a write lock while it is open. Fall back to a throwaway
# copy so exploration keeps working instead of failing on the lock.
if (( status != 0 )) && grep -qiE 'conflicting lock|could not set lock|database is locked' <<<"$out"; then
  target="$ROOT/tmp/readonly-snapshot.duckdb"
  mkdir -p "$ROOT/tmp"
  cp -f "$DB" "$target"
  rm -f "$target.wal"
  out="$(run)"
  status=$?
fi

end=$(date +%s%3N)
ms=$(( end - start ))

printf '%s\n' "$out"

if (( do_log )); then
  mkdir -p "$(dirname "$LOG")"
  [[ -f "$LOG" ]] || printf '# Query log\n\nAppend-only record of queries run against db/oltp.duckdb.\n' > "$LOG"
  {
    printf '\n## %s (exit %d, %d ms)\n\n```sql\n%s\n```\n' \
      "$(date '+%Y-%m-%d %H:%M:%S')" "$status" "$ms" "$shown"
    if (( status != 0 )); then
      printf '\nerror:\n\n```\n%s\n```\n' "$out"
    fi
  } >> "$LOG"
fi

exit "$status"
