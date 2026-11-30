# Transaction history and archive v2

- Three separate fact tables, one per type: work order, purchase order, sales order.
- Each is a subtype of the original source tables: transaction history and transaction history archive.
- A core table may be added later if needed. Not needed for now.

## Grains
| fact table | grain | rows |
|---|---|---|
| fact_purchase_order_detail | one row per purchase order line: one product on one purchase order | 8,845 |
| fact_sales_order_detail | one row per sales order line: a customer buying a specific product from a salesperson | 121,317 |
| fact_work_order | one row per work order on a specific product | 72,591 |

## Conformed dimensions (soon to be conformed)

- dim_date
  - order date
  - start date
  - end date
  - due date
  - ship date
- dim_product

## Files

- [fact_work_order_transaction_history](fact_work_order_transaction_history.md)
