# salesperson

## Decision

Import the salesperson descriptive context into `dim_employee`, rather than keeping a separate `dim_salesperson`.

Only 17 of 290 employees are salespeople, so most rows will be null for those columns. That is accepted for the incremental approach. It is not really flattening a normalized dimension; it is fetching the extended, special function of the salesperson into the employee. No matching Kimball theory found for this. **look for this later.**

Note: I could be wrong about this. It is recorded as a decision, not a proof.

## Columns to import into dim_employee

| column | source |
|---|---|
| territory_id | Sales.SalesPerson.TerritoryID |
| sales_quota | Sales.SalesPerson.SalesQuota |
| bonus | Sales.SalesPerson.Bonus |
| commission_pct | Sales.SalesPerson.CommissionPct |
| sales_ytd | Sales.SalesPerson.SalesYTD |
| sales_last_year | Sales.SalesPerson.SalesLastYear |

## Open

- Whether these numeric columns are descriptive context or measures. See the salesperson issue in `todo.md`.
- Whether `territory_id` belongs here or stays a fact key only.

## Built

`is_salesperson` flag added. Non-salespeople keep nulls, no "N/A" text.

`dim_employee` now carries `territory_id`, `sales_quota`, `bonus`, `commission_pct`, `sales_ytd`, `sales_last_year`, from a left join to `Sales.SalesPerson`.

14 of 290 employees match, 276 nulls. 3 of the 17 salespeople have null territory and quota in the source, so a null does not always mean "not a salesperson".

Facts renamed from `salesperson_sk` to `employee_sk`:

- fact_sales_order_detail
- fact_sales_order_transaction_history
- fact_sales_order_reason
- fact_sales_person_quota_history
- fact_sales_territory_history
