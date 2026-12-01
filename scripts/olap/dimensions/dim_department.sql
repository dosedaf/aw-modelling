-- dim_department
-- Grain: one row per HumanResources.Department.

CREATE OR REPLACE TABLE dim_department AS
SELECT row_number() OVER (ORDER BY DepartmentID) AS department_sk,
       DepartmentID AS department_id,
       Name AS name,
       GroupName AS group_name
FROM oltp.HumanResources.Department;
