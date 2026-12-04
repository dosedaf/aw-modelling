# product_special_offer

## Grain

One row represents a special offer on a specific product.

## Dimensions

| column | role |
|---|---|
| product_special_offer_sk | surrogate key, generated |
| product_sk | ProductID → dim_product |
| special_offer_sk | SpecialOfferID → dim_special_offer |

Built: 538 rows, 0 product nulls, 0 offer nulls.

## Measures

None. Factless fact table.

## Dropped

- rowguid
- modified_date

## Source

`Sales.SpecialOfferProduct`
