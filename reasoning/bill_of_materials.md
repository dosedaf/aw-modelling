# bill_of_materials

> `BOMLevel` shows the depth in the product hierarchy. 0 is the actual product, greater than 0 is a subcomponent of the parent. A bike has a crank set, the crank set has a bottom bracket. Not resolved whether that needs anything special. Loading it into OLAP as it is, because this is analytics. **look for this later.**

## Grain

One row represents a subcomponent used to assemble a product.

## Dimensions

| column | role |
|---|---|
| bill_of_materials_sk | surrogate key, generated |
| product_assembly_sk | ProductAssemblyID → dim_product, named SK |
| component_sk | ComponentID → dim_product, named SK |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date |
| unit_measure_sk | UnitMeasureCode → dim_unit_measure, not built yet |

## Descriptive context

| column | role |
|---|---|
| bom_level | standalone column, hierarchy depth |

## Measures

| column |
|---|
| per_assembly_qty |

## Dropped

- modified_date

## Open

- Whether these two should be named `_id` or `_sk`. They point at `dim_product` in two roles. **look for this later.**
- `dim_unit_measure` has to be built first.

## Source

`Production.BillOfMaterials`

## Fact table

`fact_bill_of_materials` — built: 2,679 rows.

| column | source |
|---|---|
| bill_of_materials_sk | generated |
| product_assembly_sk | ProductAssemblyID → dim_product, NULL on 103 top-level rows |
| component_sk | ComponentID → dim_product |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date |
| unit_measure_sk | UnitMeasureCode → dim_unit_measure |
| bom_level | BillOfMaterials.BOMLevel |
| per_assembly_qty | BillOfMaterials.PerAssemblyQty |

Checks: 2,679 rows, 2,679 distinct keys, 103 null assemblies, 0 null components, 0 null unit measures.
