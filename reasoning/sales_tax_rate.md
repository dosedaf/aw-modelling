# sales_tax_rate

> I do not think having a standalone StateProvinceID column and then a whole separate table for the same descriptive context is right, just so I can have the sales tax rate.

## Grain

The sales tax rate for each state province.

## Dimensions

| column | role |
|---|---|
| sales_tax_rate_sk | surrogate key, generated |
| sales_tax_rate_id | natural key |
| state_province_sk | StateProvinceID → dim_state_province, not built yet |

## Measures

| column |
|---|
| tax_rate |

## Standalone descriptive context

| column | source |
|---|---|
| tax_type | SalesTaxRate.TaxType |
| name | SalesTaxRate.Name |

Note: tax_rate as a fact is not a problem. It can still be fetched to extend descriptive context.

## Dropped

- rowguid
- modified_date

## Missing dimension

- dim_state_province (built, 181 rows)

## Source

`Sales.SalesTaxRate`

## Fact table

`fact_sales_tax_rate` — built: 29 rows.

| column | source |
|---|---|
| sales_tax_rate_sk | generated |
| sales_tax_rate_id | SalesTaxRate.SalesTaxRateID |
| state_province_sk | StateProvinceID → dim_state_province |
| tax_type | SalesTaxRate.TaxType |
| name | SalesTaxRate.Name |
| tax_rate | SalesTaxRate.TaxRate |

Checks: 29 rows, 29 distinct keys, 0 state nulls.
