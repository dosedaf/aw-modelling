-- fact_work_order_routing
-- Grain: one row per operation sequence on a work order.
-- Dimensions: dim_product, dim_date (scheduled and actual dates), dim_location.

CREATE OR REPLACE TABLE fact_work_order_routing AS
SELECT row_number() OVER (ORDER BY w.WorkOrderID, w.OperationSequence) AS work_order_routing_sk,
       w.WorkOrderID AS work_order_id,
       p.product_sk,
       CAST(strftime(w.ScheduledStartDate, '%Y%m%d') AS INTEGER) AS scheduled_start_date_key,
       CAST(strftime(w.ScheduledEndDate, '%Y%m%d') AS INTEGER) AS scheduled_end_date_key,
       CAST(strftime(w.ActualStartDate, '%Y%m%d') AS INTEGER) AS actual_start_date_key,
       CAST(strftime(w.ActualEndDate, '%Y%m%d') AS INTEGER) AS actual_end_date_key,
       w.OperationSequence AS operation_sequence,
       l.location_sk,
       w.ActualResourceHrs AS actual_resource_hrs,
       w.PlannedCost AS planned_cost,
       w.ActualCost AS actual_cost
FROM oltp.Production.WorkOrderRouting w
LEFT JOIN dim_product p ON p.product_id = w.ProductID
LEFT JOIN dim_location l ON l.location_id = w.LocationID;
