-- fact_sales_order_reason
-- Grain: one row per sales order and sales reason.
-- Factless fact table: no measures.

CREATE OR REPLACE TABLE fact_sales_order_reason AS
SELECT
    row_number() OVER (ORDER BY r.SalesOrderID, r.SalesReasonID) AS sales_order_reason_sk,
    r.SalesOrderID AS sales_order_id,
    d.sales_reason_sk
FROM oltp.Sales.SalesOrderHeaderSalesReason r
LEFT JOIN dim_sales_reason d ON d.sales_reason_id = r.SalesReasonID;
