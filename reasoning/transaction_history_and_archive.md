# Transaction history and archive

## Joinable fact

This is a joinable fact: `reference_order_id` and `reference_order_line_id` point into one of three fact tables, depending on `transaction_type`.

| transaction_type | fact table |
|---|---|
| S | fact_sales_order_detail |
| P | fact_purchase_order_detail |
| W | fact_work_order_detail (not built yet) |

## Thinking: conformed dimensions

Maybe we can bring conformed dimensions into this so the facts become shareable. Right now the transaction history fact would point at another fact table through the reference order columns; that is, fact into fact. Maybe instead we add dimensions that can be conformed, so the fact joins through shared dimensions rather than through another fact. The transaction history and archive fact would still be there either way.

I only know conformed dimensions at a high level: they let facts share the same dimensions so measures can be integrated or compared. I don't know yet whether that is the right move here, or how the reference order columns would fit into it. Not concluded: this is still a thought, not a decision.

## Thinking: which fact shape

Transaction history and archive reference another fact table, or at least a table that has its own measures. That makes them hard to integrate, because the three target fact tables (sales order, purchase order, work order) have different dimensions.

Approaches I thought about:

1. Three separate transaction history facts, one per order type. Feels like overkill.
2. Flatten the referenced fact's attributes into this fact. Feels stupid.
3. Some kind of generic fact table. Maybe. Not sure.

Not decided. Come back to this after the other fact tables are finished.

## Grain

One row represents one transaction history record: a specific product on an order line.

## Dimensions

| fact column | dimension | source |
|---|---|---|
| product_id | dim_product | Production.Product (exists) |
| reference_order_id | fact_sales_order_detail / fact_purchase_order_detail / fact_work_order_detail | Production.TransactionHistory |
| reference_order_line_id | fact_sales_order_detail / fact_purchase_order_detail / fact_work_order_detail | Production.TransactionHistory |
| transaction_date_key | dim_date | derived from TransactionDate → dim_date.date_key |

## Measures

| column | source |
|---|---|
| quantity | Production.TransactionHistory |
| actual_cost | Production.TransactionHistory |

## Dropped

- modified_date

## Date keys

`transaction_date_key` = `yyyymmdd` from `TransactionDate`, pointing at `dim_date.date_key`.

## Sources

| table | rows | first date | last date | TransactionID range |
|---|---|---|---|---|
| Production.TransactionHistoryArchive | 89,253 | 2022-04-15 | 2024-07-29 | 1 – 89,253 |
| Production.TransactionHistory | 113,443 | 2024-07-30 | 2025-08-02 | 100,000 – 213,442 |

Both tables have identical schemas (9 columns). They split at 2024-07-29 / 2024-07-30. Together: 202,696 rows.

## Known from the data

- `TransactionType` has three values: `S` (74,575), `W` (31,002), `P` (7,866).
- `ReferenceOrderID` does not always mean the same table:
  - `S` → SalesOrderID
  - `W` → WorkOrderID
  - `P` → PurchaseOrderID
- `ReferenceOrderLineID` is the line number *within* the order, not `SalesOrderDetailID`. Joining it directly to `SalesOrderDetailID` gives zero matches; it must be matched against `row_number() over (partition by SalesOrderID order by SalesOrderDetailID)`.
- Transaction IDs are not contiguous across the two tables: they jump from 89,253 to 100,000.
