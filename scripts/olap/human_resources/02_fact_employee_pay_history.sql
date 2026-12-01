-- fact_employee_pay_history
-- Grain: one row per employee payment history record.

CREATE OR REPLACE TABLE fact_employee_pay_history AS
SELECT
    row_number() OVER (ORDER BY p.BusinessEntityID, p.RateChangeDate) AS employee_pay_history_sk,
    e.employee_sk,
    CAST(strftime(p.RateChangeDate, '%Y%m%d') AS INTEGER) AS rate_change_date_key,
    p.Rate AS rate,
    p.PayFrequency AS pay_frequency
FROM oltp.HumanResources.EmployeePayHistory p
LEFT JOIN dim_employee e ON e.business_entity_id = p.BusinessEntityID;
