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
| sales_order_id | natural key |
| sales_reason_sk | key to dim_sales_reason |

Built: 27,647 rows, 23,012 orders, 0 null reason keys. No measures.

## Notes

`sales_order_id` is not a dimension. It is the natural key from the order side. There is no `fact_sales_order_header` to point at, and the sales fact was built at line grain with the header dimensions stripped. The source bridge table uses the order header, so a separate factless fact table is the way to keep it.

Putting `sales_order_id` here is probably wrong as a dimension key. **look for this later.** The right key would be a sales order dimension or a header-grain fact, neither of which exists.

Source: `Sales.SalesOrderHeaderSalesReason`.
