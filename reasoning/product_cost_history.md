# product_cost_history

## Grain

One row represents a cost history record for a specific product.

## Dimensions

| column | role |
|---|---|
| product_cost_history_sk | surrogate key, generated |
| product_sk | ProductID → dim_product |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date, NULL while the interval is open |

Built: 395 rows, 0 product nulls, 0 start date nulls, 195 open intervals.

## Measures

| column |
|---|
| standard_cost |

`standard_cost` is the value the cost history is about. Numeric, kept standalone.

## Dropped

- modified_date

## Source

`Production.ProductCostHistory`
