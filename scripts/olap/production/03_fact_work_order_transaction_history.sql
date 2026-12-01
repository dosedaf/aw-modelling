-- fact_work_order_transaction_history
-- Grain: one row per W transaction record, for a work order to make a specific product.
-- Source is both TransactionHistory and TransactionHistoryArchive (identical schema).
-- Transaction history points at the work order table, not at work order routing.

CREATE OR REPLACE TABLE fact_work_order_transaction_history AS
WITH tx AS (
    SELECT * FROM oltp.Production.TransactionHistory WHERE TransactionType = 'W'
    UNION ALL
    SELECT * FROM oltp.Production.TransactionHistoryArchive WHERE TransactionType = 'W'
)
SELECT
    row_number() OVER (ORDER BY t.TransactionID) AS work_order_transaction_sk,
    t.TransactionID AS transaction_id,
    p.product_sk,
    CAST(strftime(t.TransactionDate, '%Y%m%d') AS INTEGER) AS transaction_date_key,
    CAST(strftime(w.StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
    CAST(strftime(w.EndDate, '%Y%m%d') AS INTEGER) AS end_date_key,
    CAST(strftime(w.DueDate, '%Y%m%d') AS INTEGER) AS due_date_key,
    t.Quantity AS quantity,
    t.ActualCost AS actual_cost
FROM tx t
LEFT JOIN oltp.Production.WorkOrder w ON w.WorkOrderID = t.ReferenceOrderID
LEFT JOIN dim_product p ON p.product_id = t.ProductID;
