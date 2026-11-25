# Query log

Append-only record of queries run against `db/oltp.duckdb` through `./q`.
Written automatically: timestamp, exit code, duration, then the SQL.

## 2026-11-25 17:11:23 (exit 0, 26 ms)

```sql
select count(*) as orders from sales.salesorderheader
```
