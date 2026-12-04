-- fact_sales_person_quota_history
-- Grain: one row per salesperson quota history record.

CREATE OR REPLACE TABLE fact_sales_person_quota_history AS
SELECT
    row_number() OVER (ORDER BY q.BusinessEntityID, q.QuotaDate) AS sales_person_quota_history_sk,
    e.employee_sk AS salesperson_sk,
    CAST(strftime(q.QuotaDate, '%Y%m%d') AS INTEGER) AS quota_date_key,
    q.SalesQuota AS sales_quota
FROM oltp.Sales.SalesPersonQuotaHistory q
LEFT JOIN dim_employee e ON e.business_entity_id = q.BusinessEntityID;
