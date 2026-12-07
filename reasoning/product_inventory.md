# product_inventory

## Grain

One row per product in a location, at a shelf and bin.

## Dimensions

| column | role |
|---|---|
| product_inventory_sk | surrogate key, generated |
| product_sk | ProductID → dim_product |
| location_sk | LocationID → dim_location |

## Descriptive context

| column | role |
|---|---|
| shelf | standalone column |
| bin | standalone column |

## Measures

| column |
|---|
| quantity |

## Dropped

- rowguid
- modified_date

## Source

`Production.ProductInventory`

## Fact table

`fact_product_inventory` — built: 1,069 rows.

| column | source |
|---|---|
| product_inventory_sk | generated |
| product_sk | ProductID → dim_product |
| location_sk | LocationID → dim_location |
| shelf | ProductInventory.Shelf |
| bin | ProductInventory.Bin |
| quantity | ProductInventory.Quantity |

Checks: 1,069 rows, 1,069 distinct keys, 0 product nulls, 0 location nulls.
