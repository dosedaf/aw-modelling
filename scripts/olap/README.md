# OLAP build files

One file per table, grouped by business process. `scripts/build_aw_olap.sql` is
the manifest: it attaches `db/oltp.duckdb` read-only, reads these files in
dependency order, and detaches.

Run from the repo root. Nested `.read` paths resolve against the current
directory, not against the manifest.

```
make olap
```

Every file is idempotent (`CREATE OR REPLACE`). Each fact file ends with a
self-check `SELECT`, so `make olap` prints grain and coverage numbers per table.

## Order

1. `dimensions/` first. They are conformed: the same tables feed every process.
2. Facts second. Each fact joins to the dimensions above.

## Dimensions

| File | Table | Grain | Source |
| --- | --- | --- | --- |
| `dimensions/dim_date.sql` | `dim_date` | one row per calendar day, 2005-01-01 to 2026-12-31 | generated series |
| `dimensions/dim_product.sql` | `dim_product` | one row per product, subcategory/category/model flattened | `Production.Product` |
| `dimensions/dim_customer.sql` | `dim_customer` | one row per customer, person and store flattened | `Sales.Customer` |
| `dimensions/dim_territory.sql` | `dim_territory` | one row per sales territory | `Sales.SalesTerritory` |
| `dimensions/dim_address.sql` | `dim_address` | one row per address, state and territory flattened | `Person.Address` |
| `dimensions/dim_credit_card.sql` | `dim_credit_card` | one row per credit card | `Sales.CreditCard` |
| `dimensions/dim_currency_rate.sql` | `dim_currency_rate` | one row per currency rate, date snowflaked to `dim_date` | `Sales.CurrencyRate` |
| `dimensions/dim_special_offer.sql` | `dim_special_offer` | one row per special offer, dates snowflaked to `dim_date` | `Sales.SpecialOffer` |
| `dimensions/dim_employee.sql` | `dim_employee` | one row per employee, person name and title flattened | `HumanResources.Employee` |
| `dimensions/dim_vendor.sql` | `dim_vendor` | one row per vendor | `Purchasing.Vendor` |
| `dimensions/dim_ship_method.sql` | `dim_ship_method` | one row per ship method, shared by sales and purchasing | `Purchasing.ShipMethod` |
| `dimensions/dim_scrap_reason.sql` | `dim_scrap_reason` | one row per scrap reason | `Production.ScrapReason` |

## Facts

| File | Table | Grain | Reasoning |
| --- | --- | --- | --- |
| `sales/01_fact_sales_order_detail.sql` | `fact_sales_order_detail` | one row per sales order line | `reasoning/sales_order_detail.md` |
| `sales/02_fact_sales_order_transaction_history.sql` | `fact_sales_order_transaction_history` | one row per S transaction record, at the sales order line | `reasoning/fact_sales_order_transaction_history.md`, `reasoning/transaction_history_and_archive.md` |
| `purchasing/01_fact_purchase_order_detail.sql` | `fact_purchase_order_detail` | one row per purchase order line | no dedicated doc yet |
| `purchasing/02_fact_purchase_order_transaction_history.sql` | `fact_purchase_order_transaction_history` | one row per P transaction record, at the purchase order line | `reasoning/fact_purchase_order_transaction_history.md` |
| `production/01_fact_work_order.sql` | `fact_work_order` | one row per work order on one product | `reasoning/work_order.md` (on hold, see `reasoning/fact_work_order_transaction_history.md`) |

Open issues and the struggle log live in `todo.md` and `reasoning/struggles.md`.
