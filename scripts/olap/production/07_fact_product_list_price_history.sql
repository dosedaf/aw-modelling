-- fact_product_list_price_history
-- Grain: one row per list price history record for a product.

CREATE OR REPLACE TABLE fact_product_list_price_history AS
SELECT
    row_number() OVER (ORDER BY h.ProductID, h.StartDate) AS product_list_price_history_sk,
    p.product_sk,
    CAST(strftime(h.StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
    CAST(strftime(h.EndDate, '%Y%m%d') AS INTEGER) AS end_date_key,
    h.ListPrice AS list_price
FROM oltp.Production.ProductListPriceHistory h
LEFT JOIN dim_product p ON p.product_id = h.ProductID;
