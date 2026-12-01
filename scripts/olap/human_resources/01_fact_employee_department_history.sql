-- fact_employee_department_history
-- Grain: one row per employee department history interval.
-- Factless fact table: dimensions only, no measures.

CREATE OR REPLACE TABLE fact_employee_department_history AS
SELECT
    row_number() OVER (ORDER BY h.BusinessEntityID, h.StartDate) AS employee_department_history_sk,
    e.employee_sk,
    d.department_sk,
    s.shift_sk,
    CAST(strftime(h.StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
    CAST(strftime(h.EndDate, '%Y%m%d') AS INTEGER) AS end_date_key
FROM oltp.HumanResources.EmployeeDepartmentHistory h
LEFT JOIN dim_employee e ON e.business_entity_id = h.BusinessEntityID
LEFT JOIN dim_department d ON d.department_id = h.DepartmentID
LEFT JOIN dim_shift s ON s.shift_id = h.ShiftID;
