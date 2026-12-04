# product_vendor

## Grain

One row represents a specification of a vendor on a specific product.

Note: confused about how to phrase this. A product can be supplied by one or more vendors, and each vendor has its own terms: price, quantity, lead time. So a row is the product detail or requirements from a specific vendor.

## Dimensions

| column | role |
|---|---|
| product_vendor_sk | surrogate key, generated |
| product_sk | ProductID → dim_product |
| vendor_sk | BusinessEntityID → dim_vendor |
| last_receipt_date_key | LastReceiptDate → dim_date |
| unit_measure_code | standalone column, descriptive context |

## Measures

| column |
|---|
| average_lead_time |
| standard_price |
| last_receipt_cost |
| min_order_qty |
| max_order_qty |
| on_order_qty |

## Dropped

- modified_date

## Note

Some of these may be descriptive context rather than measures, depending on whether we aggregate them. Standard price, for example, could stay descriptive or become a measure. Not decided.

**look for this later.**

## Source

`Purchasing.ProductVendor`

## Fact table

`fact_product_vendor` — built: 460 rows.

| column | source |
|---|---|
| product_vendor_sk | generated |
| product_sk | ProductVendor.ProductID → dim_product |
| vendor_sk | ProductVendor.BusinessEntityID → dim_vendor |
| last_receipt_date_key | LastReceiptDate → dim_date |
| unit_measure_code | ProductVendor.UnitMeasureCode |
| average_lead_time | ProductVendor.AverageLeadTime |
| standard_price | ProductVendor.StandardPrice |
| last_receipt_cost | ProductVendor.LastReceiptCost |
| min_order_qty | ProductVendor.MinOrderQty |
| max_order_qty | ProductVendor.MaxOrderQty |
| on_order_qty | ProductVendor.OnOrderQty |

Checks: 460 rows, 0 product nulls, 0 vendor nulls, 0 date nulls, 0 date orphans.
