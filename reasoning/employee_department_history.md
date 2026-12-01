# employee_department_history

Not a fact table with measures. Decided: model it as a factless fact table, standalone, for now.

## Grain

One row represents an employee's department history.

## Dimensions

| column | role |
|---|---|
| employee_department_history_sk | surrogate key, generated |
| employee_sk | BusinessEntityID → dim_employee |
| department_sk | DepartmentID → dim_department (not built yet) |
| shift_sk | ShiftID → dim_shift (not built yet) |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date |

## Missing dimensions

Both are now built:

- dim_department (16 rows)
- dim_shift (3 rows)

## Measures

None. Factless fact table.

## Dropped

(to decide)

## Note

`HumanResources.EmployeeDepartmentHistory` is also what could turn `dim_employee` into a type 2 slowly changing dimension, with one row per employee version and valid from and valid to.

Not now. v1 is incremental, so it stays a standalone factless fact. Revisit if the project is modelled fully. See `reasoning/dim_employee.md`.

## Fact table

`fact_employee_department_history` — built: 296 rows. Factless, no measures.

| column | source |
|---|---|
| employee_department_history_sk | generated |
| employee_sk | EmployeeDepartmentHistory.BusinessEntityID → dim_employee |
| department_sk | EmployeeDepartmentHistory.DepartmentID → dim_department |
| shift_sk | EmployeeDepartmentHistory.ShiftID → dim_shift |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date, NULL while the interval is open |

Checks: 296 rows, 296 distinct keys, 0 employee nulls, 0 department nulls, 0 shift nulls, 290 open intervals.
