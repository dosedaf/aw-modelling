# state_province

## Grain

One row per state province.

Built: 181 rows.

## Columns

| column | role |
|---|---|
| state_province_sk | surrogate key, generated |
| state_province_id | natural key |
| state_province_code | attribute |
| country_region_code | attribute |
| is_only_state_province_flag | attribute |
| name | attribute |
| territory_id | attribute, kept for lineage |
| territory_name | Sales.SalesTerritory.Name |
| territory_group | Sales.SalesTerritory.Group |
| territory_country_region_code | Sales.SalesTerritory.CountryRegionCode |

Territory flattened in. Fixed 1:N, 10 territories, no bridge.

## Dropped

- rowguid
- modified_date

## Source

`Person.StateProvince`
