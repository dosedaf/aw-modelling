# product_list_price_history

## Grain

One row per list price history record for a specific product.

## Dimensions

| column | role |
|---|---|
| product_list_price_history_sk | surrogate key, generated |
| product_sk | ProductID → dim_product |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date |

## List price

| column | role |
|---|---|
| list_price | either descriptive context or a measure |

Note: whether `list_price` is descriptive context or a measure depends on how people query it. If it is only descriptive, this is a factless fact table. If it is a measure, this is a fact table. It does not really matter as long as the table exists and the value is carried.

## Dropped

- modified_date

## Source

`Production.ProductListPriceHistory`

## Fact table

`fact_product_list_price_history` — built: 395 rows.

| column | source |
|---|---|
| product_list_price_history_sk | generated |
| product_sk | ProductID → dim_product |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date |
| list_price | ProductListPriceHistory.ListPrice |

Checks: 395 rows, 395 distinct keys, 0 product nulls, 195 open intervals.
