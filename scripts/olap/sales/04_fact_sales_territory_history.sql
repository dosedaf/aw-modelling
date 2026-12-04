-- fact_sales_territory_history
-- Grain: one row per salesperson territory history interval.
-- Factless fact table: dimensions only, no measures.

CREATE OR REPLACE TABLE fact_sales_territory_history AS
SELECT
    row_number() OVER (ORDER BY h.BusinessEntityID, h.StartDate) AS sales_territory_history_sk,
    e.employee_sk AS salesperson_sk,
    t.territory_sk,
    CAST(strftime(h.StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
    CAST(strftime(h.EndDate, '%Y%m%d') AS INTEGER) AS end_date_key
FROM oltp.Sales.SalesTerritoryHistory h
LEFT JOIN dim_employee e ON e.business_entity_id = h.BusinessEntityID
LEFT JOIN dim_territory t ON t.territory_id = h.TerritoryID;
