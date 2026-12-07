# unit_measure

## Grain

One row per unit measure code.

Built: 38 rows.

## Columns

| column | role |
|---|---|
| unit_measure_sk | surrogate key, generated |
| unit_measure_code | natural key |
| name | attribute |

## Dropped

- modified_date

## Used by

- `fact_product_vendor` (currently still the natural key, `unit_measure_code`)
- `Production.BillOfMaterials` (not built yet)

## Note

`fact_product_vendor` carries `unit_measure_code` as a natural key, and there is no `dim_unit_measure` built, so it points at nothing. Using `unit_measure_sk` is better and consistent with the other facts, but it needs the dimension first.

## Source

`Production.UnitMeasure`
