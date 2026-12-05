-- dim_employee: one row per HumanResources.Employee.
-- Person name, title and PersonType flattened onto the employee row.
-- NationalIDNumber, LoginID and rowguid dropped.
-- Source: oltp.HumanResources.Employee (+ Person.Person).

CREATE OR REPLACE TABLE dim_employee AS
SELECT row_number() OVER (ORDER BY e.BusinessEntityID) AS employee_sk,
       e.BusinessEntityID AS business_entity_id,
       e.OrganizationNode AS organization_node,
       e.OrganizationLevel AS organization_level,
       e.JobTitle AS job_title,
       e.BirthDate AS birth_date,
       e.MaritalStatus AS marital_status,
       e.Gender AS gender,
       e.HireDate AS hire_date,
       e.SalariedFlag AS salaried_flag,
       e.VacationHours AS vacation_hours,
       e.SickLeaveHours AS sick_leave_hours,
       e.CurrentFlag AS current_flag,
       p.FirstName AS first_name,
       p.LastName AS last_name,
       p.Title AS title,
       p.EmailPromotion AS email_promotion,
       p.PersonType AS person_type,
       s.TerritoryID AS territory_id,
       s.SalesQuota AS sales_quota,
       s.Bonus AS bonus,
       s.CommissionPct AS commission_pct,
       s.SalesYTD AS sales_ytd,
       s.SalesLastYear AS sales_last_year,
       s.BusinessEntityID IS NOT NULL AS is_salesperson
FROM oltp.HumanResources.Employee e
JOIN oltp.Person.Person p ON p.BusinessEntityID = e.BusinessEntityID
LEFT JOIN oltp.Sales.SalesPerson s ON s.BusinessEntityID = e.BusinessEntityID;
