SHELL := /bin/bash
DB    := db/oltp.duckdb
OLAP  := db/aw-olap.duckdb
CSV   := data/raw/csv

.PHONY: all data oltp olap ui help clean

all: oltp

help:
	@echo "make data   fetch and unpack the AdventureWorks OLTP sample (~17 MB, once)"
	@echo "make oltp   build $(DB) from data/raw/csv"
	@echo "make olap   build $(OLAP) from $(DB) (stop the UI first)"
	@echo "make ui     open the DuckDB web UI on $(DB)"
	@echo "make clean  remove the built database (keeps the download)"

data: $(CSV)/instawdb.sql

$(CSV)/instawdb.sql:
	./scripts/fetch_data.sh

oltp: $(DB)

$(DB): $(CSV)/instawdb.sql scripts/build_oltp.py
	python3 scripts/build_oltp.py

olap:
	@echo "building $(OLAP); the DuckDB UI must be stopped (tmux kill-session -t aw-olap)"
	@duckdb $(OLAP) -c ".read scripts/build_aw_olap.sql"

ui: $(DB)
	@duckdb -c "INSTALL ui;" >/dev/null 2>&1 || true
	@if [ -t 0 ]; then \
	  echo "opening http://localhost:4213  (ctrl-c to stop)"; \
	  duckdb -ui $(DB); \
	else \
	  echo "make ui needs a terminal: the DuckDB UI stays attached to the shell."; \
	  echo "run it yourself, or use ./q for one-off queries."; \
	  exit 1; \
	fi

clean:
	rm -f $(DB) $(DB).wal
	@echo "removed $(DB); data/raw left in place"
