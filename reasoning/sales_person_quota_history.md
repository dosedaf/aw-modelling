# sales_person_quota_history

> Is one date enough? What is the history here supposed to mean?

## Grain

One row represents a salesperson's quota history.

## Dimensions

| column | role |
|---|---|
| sales_person_quota_history_sk | surrogate key, generated |
| salesperson_sk | BusinessEntityID → the salesperson dimension, which is still unresolved (employee or separate salesperson) |
| quota_date_key | QuotaDate → dim_date |

## Measures

| column |
|---|
| sales_quota |

## Dropped

- rowguid
- modified_date

## Source

`Sales.SalesPersonQuotaHistory`

## Fact table

`fact_sales_person_quota_history` — built: 163 rows.

| column | source |
|---|---|
| sales_person_quota_history_sk | generated |
| salesperson_sk | SalesPersonQuotaHistory.BusinessEntityID → dim_employee |
| quota_date_key | QuotaDate → dim_date |
| sales_quota | SalesPersonQuotaHistory.SalesQuota |

Checks: 163 rows, 163 distinct keys, 0 salesperson nulls, 0 date nulls, 0 date orphans.
