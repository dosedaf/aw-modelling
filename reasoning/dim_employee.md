# dim_employee

Current: type 1, one row per employee (290 rows). Built from `HumanResources.Employee` plus `Person.Person`.

## Possible type 2 later

`HumanResources.EmployeeDepartmentHistory` could turn this into a type 2 dimension: one row per employee version, with `valid_from`, `valid_to`, `is_current`, and a new surrogate key per version.

Not now. v1 is incremental, so `EmployeeDepartmentHistory` is modelled as a standalone factless fact for now. If the project is later modelled fully, this can be revisited.
