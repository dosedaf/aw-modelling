-- fact_purchase_order_transaction_history
-- Grain: one row per P transaction record, at the purchase order line it belongs to.
-- Source is both TransactionHistory and TransactionHistoryArchive (identical schema).
-- Dimensions: dim_product, dim_date (transaction/order/ship/due).

CREATE OR REPLACE TABLE fact_purchase_order_transaction_history AS
WITH tx AS (
    SELECT * FROM oltp.Production.TransactionHistory WHERE TransactionType = 'P'
    UNION ALL
    SELECT * FROM oltp.Production.TransactionHistoryArchive WHERE TransactionType = 'P'
),
d AS (
    SELECT *,
           row_number() OVER (PARTITION BY PurchaseOrderID ORDER BY PurchaseOrderDetailID) AS line_no
    FROM oltp.Purchasing.PurchaseOrderDetail
)
SELECT
    row_number() OVER (ORDER BY t.TransactionID) AS purchase_order_transaction_sk,
    t.TransactionID AS transaction_id,
    CAST(strftime(t.TransactionDate, '%Y%m%d') AS INTEGER) AS transaction_date_key,
    t.TransactionType AS transaction_type,
    h.VendorID AS vendor_id,
    h.ShipMethodID AS ship_method_id,
    h.EmployeeID AS employee_id,
    p.product_sk,
    CAST(strftime(h.OrderDate, '%Y%m%d') AS INTEGER) AS order_date_key,
    CAST(strftime(h.ShipDate, '%Y%m%d') AS INTEGER) AS ship_date_key,
    CAST(strftime(d.DueDate, '%Y%m%d') AS INTEGER) AS due_date_key,
    t.Quantity AS quantity,
    t.ActualCost AS actual_cost
FROM tx t
LEFT JOIN oltp.Purchasing.PurchaseOrderHeader h ON h.PurchaseOrderID = t.ReferenceOrderID
LEFT JOIN d ON d.PurchaseOrderID = t.ReferenceOrderID AND d.line_no = t.ReferenceOrderLineID
LEFT JOIN dim_product p ON p.product_id = t.ProductID;

-- Self-check: grain, join coverage, date coverage.
SELECT
    (SELECT count(*) FROM fact_purchase_order_transaction_history) AS fact_rows,
    (SELECT count(DISTINCT purchase_order_transaction_sk) FROM fact_purchase_order_transaction_history) AS distinct_sk,
    (SELECT count(DISTINCT transaction_id) FROM fact_purchase_order_transaction_history) AS distinct_transaction_id,
    (SELECT count(*) FROM fact_purchase_order_transaction_history WHERE vendor_id IS NULL) AS header_nulls,
    (SELECT count(*) FROM fact_purchase_order_transaction_history WHERE due_date_key IS NULL) AS detail_nulls,
    (SELECT count(*) FROM fact_purchase_order_transaction_history WHERE product_sk IS NULL) AS product_nulls,
    (SELECT sum(quantity) FROM fact_purchase_order_transaction_history) AS quantity,
    (SELECT sum(actual_cost) FROM fact_purchase_order_transaction_history) AS actual_cost;
