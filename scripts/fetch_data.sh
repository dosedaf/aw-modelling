#!/usr/bin/env bash
# Download and unpack the official AdventureWorks OLTP sample as a bcp CSV dump.
# Idempotent: re-running it is cheap and never re-downloads a complete extract.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RAW="$ROOT/data/raw"
ZIP="$RAW/AdventureWorks-oltp-install-script.zip"
CSV="$RAW/csv"
URL="https://github.com/microsoft/sql-server-samples/releases/download/adventureworks/AdventureWorks-oltp-install-script.zip"

mkdir -p "$RAW"

if [[ -f "$CSV/instawdb.sql" ]]; then
  echo "data: already extracted at data/raw/csv ($(find "$CSV" -name '*.csv' | wc -l) csv files)"
  exit 0
fi

if [[ ! -s "$ZIP" ]]; then
  echo "data: downloading $URL"
  curl -fL --retry 3 --retry-delay 2 --max-time 300 -o "$ZIP.part" "$URL"
  mv "$ZIP.part" "$ZIP"
else
  echo "data: using existing $(basename "$ZIP")"
fi

echo "data: verifying archive"
unzip -tq "$ZIP" >/dev/null

echo "data: extracting"
rm -rf "$CSV"
mkdir -p "$CSV"
unzip -oq "$ZIP" -d "$CSV"

if [[ ! -f "$CSV/instawdb.sql" ]]; then
  echo "data: ERROR - instawdb.sql missing from archive" >&2
  exit 1
fi

ncsv=$(find "$CSV" -maxdepth 1 -name '*.csv' | wc -l)
if (( ncsv < 60 )); then
  echo "data: ERROR - only $ncsv csv files, expected ~69" >&2
  exit 1
fi

# Upstream rebuilds this archive periodically, so record what we actually got
# instead of hard-failing on a pinned checksum.
{
  echo "url	$URL"
  echo "sha256	$(sha256sum "$ZIP" | cut -d' ' -f1)"
  echo "bytes	$(stat -c%s "$ZIP")"
  echo "csv_files	$ncsv"
  echo "fetched	$(date -Iseconds)"
} > "$RAW/PIN.txt"

echo "data: $ncsv csv files + instawdb.sql -> data/raw/csv"
echo "data: pinned in data/raw/PIN.txt"
