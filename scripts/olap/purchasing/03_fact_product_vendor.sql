-- fact_product_vendor
-- Grain: one row per vendor specification on a product.

CREATE OR REPLACE TABLE fact_product_vendor AS
SELECT
    row_number() OVER (ORDER BY pv.ProductID, pv.BusinessEntityID) AS product_vendor_sk,
    p.product_sk,
    v.vendor_sk,
    CAST(strftime(pv.LastReceiptDate, '%Y%m%d') AS INTEGER) AS last_receipt_date_key,
    pv.UnitMeasureCode AS unit_measure_code,
    pv.AverageLeadTime AS average_lead_time,
    pv.StandardPrice AS standard_price,
    pv.LastReceiptCost AS last_receipt_cost,
    pv.MinOrderQty AS min_order_qty,
    pv.MaxOrderQty AS max_order_qty,
    pv.OnOrderQty AS on_order_qty
FROM oltp.Purchasing.ProductVendor pv
LEFT JOIN dim_product p ON p.product_id = pv.ProductID
LEFT JOIN dim_vendor v ON v.business_entity_id = pv.BusinessEntityID;
