-- dim_sales_reason
-- Grain: one row per Sales.SalesReason.

CREATE OR REPLACE TABLE dim_sales_reason AS
SELECT row_number() OVER (ORDER BY SalesReasonID) AS sales_reason_sk,
       SalesReasonID AS sales_reason_id,
       Name AS name,
       ReasonType AS reason_type
FROM oltp.Sales.SalesReason;
