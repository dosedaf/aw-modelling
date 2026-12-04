-- fact_product_cost_history
-- Grain: one row per product cost history record.

CREATE OR REPLACE TABLE fact_product_cost_history AS
SELECT
    row_number() OVER (ORDER BY c.ProductID, c.StartDate) AS product_cost_history_sk,
    p.product_sk,
    CAST(strftime(c.StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
    CAST(strftime(c.EndDate, '%Y%m%d') AS INTEGER) AS end_date_key,
    c.StandardCost AS standard_cost
FROM oltp.Production.ProductCostHistory c
LEFT JOIN dim_product p ON p.product_id = c.ProductID;
