# employee_pay_history

> Should I add a range because we have the history? For now, keep it simple, one to one.

## Grain

One row represents an employee's payment history.

## Dimensions

| column | role |
|---|---|
| employee_pay_history_sk | surrogate key, generated |
| employee_sk | BusinessEntityID → dim_employee |
| rate_change_date_key | RateChangeDate → dim_date |

## Measures

| column |
|---|
| rate |
| pay_frequency |

## Dropped

- modified_date

## Source

`HumanResources.EmployeePayHistory`

## Fact table

`fact_employee_pay_history` — built: 316 rows.

| column | source |
|---|---|
| employee_pay_history_sk | generated |
| employee_sk | EmployeePayHistory.BusinessEntityID → dim_employee |
| rate_change_date_key | RateChangeDate → dim_date |
| rate | EmployeePayHistory.Rate |
| pay_frequency | EmployeePayHistory.PayFrequency |

Checks: 316 rows, 316 distinct keys, 0 employee nulls, 0 date nulls, 0 date orphans.
