-- fact_work_order
-- Grain: one row per Production.WorkOrder (one work order on one product).
-- Dimensions: dim_product, dim_scrap_reason, dim_date (start/end/due).
-- Source: oltp.Production.WorkOrder.
-- Status: on hold. Routing is distorting the transaction history; see
-- reasoning/fact_work_order_transaction_history.md.

CREATE OR REPLACE TABLE fact_work_order AS
SELECT row_number() OVER (ORDER BY w.WorkOrderID) AS work_order_sk,
       w.WorkOrderID AS work_order_id,
       p.product_sk,
       CAST(strftime(w.StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
       CAST(strftime(w.EndDate, '%Y%m%d') AS INTEGER) AS end_date_key,
       CAST(strftime(w.DueDate, '%Y%m%d') AS INTEGER) AS due_date_key,
       sr.scrap_reason_sk,
       w.OrderQty AS order_qty,
       w.StockedQty AS stocked_qty,
       w.ScrappedQty AS scrapped_qty
FROM oltp.Production.WorkOrder w
LEFT JOIN dim_product p ON p.product_id = w.ProductID
LEFT JOIN dim_scrap_reason sr ON sr.scrap_reason_id = w.ScrapReasonID;

-- Self-check: grain, dimension coverage, date coverage.
SELECT
    (SELECT count(*) FROM fact_work_order) AS fact_rows,
    (SELECT count(DISTINCT work_order_sk) FROM fact_work_order) AS distinct_sk,
    (SELECT count(DISTINCT work_order_id) FROM fact_work_order) AS distinct_id,
    (SELECT count(*) FROM fact_work_order WHERE product_sk IS NULL) AS product_nulls,
    (SELECT count(*) FROM fact_work_order WHERE scrap_reason_sk IS NULL) AS scrap_reason_nulls,
    (SELECT count(*) FROM fact_work_order f
      ANTI JOIN dim_date d ON d.date_key = f.start_date_key) AS start_date_orphans,
    (SELECT count(*) FROM fact_work_order f
      ANTI JOIN dim_date d ON d.date_key = f.end_date_key) AS end_date_orphans,
    (SELECT count(*) FROM fact_work_order f
      ANTI JOIN dim_date d ON d.date_key = f.due_date_key) AS due_date_orphans,
    (SELECT sum(order_qty) FROM fact_work_order) AS order_qty,
    (SELECT sum(stocked_qty) FROM fact_work_order) AS stocked_qty,
    (SELECT sum(scrapped_qty) FROM fact_work_order) AS scrapped_qty;
