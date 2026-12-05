# sales_reason

## dim_sales_reason

### Grain

One row per sales reason.

| column | role |
|---|---|
| sales_reason_sk | surrogate key, generated |
| sales_reason_id | natural key |
| name | attribute |
| reason_type | attribute |

Built: 10 rows. Dropped: modified_date.

Source: `Sales.SalesReason`.

## fact_sales_order_reason

Factless fact table. One row per order and sales reason.

| column | role |
|---|---|
| sales_order_reason_sk | surrogate key, generated |
| sales_order_id | degenerate dimension key |
| sales_reason_sk | key to dim_sales_reason |
| customer_sk | SalesOrderHeader.CustomerID → dim_customer |
| employee_sk | SalesOrderHeader.SalesPersonID → dim_employee |
| territory_sk | SalesOrderHeader.TerritoryID → dim_territory |
| bill_to_address_sk | SalesOrderHeader.BillToAddressID → dim_address |
| ship_to_address_sk | SalesOrderHeader.ShipToAddressID → dim_address |
| ship_method_sk | SalesOrderHeader.ShipMethodID → dim_ship_method |
| credit_card_sk | SalesOrderHeader.CreditCardID → dim_credit_card |
| currency_rate_sk | SalesOrderHeader.CurrencyRateID → dim_currency_rate |
| order_date_key | SalesOrderHeader.OrderDate → dim_date |
| due_date_key | SalesOrderHeader.DueDate → dim_date |
| ship_date_key | SalesOrderHeader.ShipDate → dim_date |

Built: 27,647 rows, 23,012 orders, 0 null reason keys. No measures.

## Notes

`sales_order_id` is a degenerate key, not a dimension. The header context is imported from the source `SalesOrderHeader` at ETL time, so the fact does not point at another fact.

Grain holds: one order plus one reason per row. Header dimensions are one to one on `SalesOrderID`, so no fan-out.

Source: `Sales.SalesOrderHeaderSalesReason` and `Sales.SalesOrderHeader`.
