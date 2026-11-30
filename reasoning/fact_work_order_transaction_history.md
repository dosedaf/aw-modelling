# fact_work_order_transaction_history

> On hold: I think I have to redo the fact work order because for something I don't know I have to make sense of everything because the fucking routing shit is fucking up the transaction history.

## Grain

One row represents a transaction history record for a work order to make a specific product.

## Dimensions

| column | role |
|---|---|
| transaction_id | natural key |
| work_order_transaction_sk | surrogate key, generated |
| transaction_date_key | date key to dim_date |
| product_sk | key to dim_product |
| transaction_type | attribute, standalone column in the fact |

Dimensions from the work order source: probably some will be taken, but not decided yet. For now only the ones listed above.

## Measures

| column |
|---|
| quantity |
| actual_cost |

## Dropped

- modified_date
