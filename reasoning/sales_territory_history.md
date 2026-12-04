# sales_territory_history

## Grain

One row represents a salesperson's territory history.

## Dimensions

| column | role |
|---|---|
| sales_territory_history_sk | surrogate key, generated |
| salesperson_sk | BusinessEntityID → salesperson |
| territory_sk | TerritoryID → dim_territory |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date |

## Measures

None. Factless fact table.

## Dropped

- rowguid
- modified_date

## Source

`Sales.SalesTerritoryHistory`

## Fact table

`fact_sales_territory_history` — built: 17 rows. Factless, no measures.

| column | source |
|---|---|
| sales_territory_history_sk | generated |
| salesperson_sk | SalesTerritoryHistory.BusinessEntityID → dim_employee |
| territory_sk | SalesTerritoryHistory.TerritoryID → dim_territory |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date, NULL while the interval is open |

Checks: 17 rows, 17 distinct keys, 0 salesperson nulls, 0 territory nulls, 13 open intervals, 0 date orphans.
