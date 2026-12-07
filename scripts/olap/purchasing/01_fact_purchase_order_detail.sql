-- fact_purchase_order_detail
-- Grain: one row per Purchasing.PurchaseOrderDetail line
-- (one purchase order line = one product on one order).
-- Header freight and tax are allocated to each line by its share of LineTotal.
-- Dimensions: dim_vendor, dim_ship_method, dim_employee, dim_date (order/ship/due).
-- Source: oltp.Purchasing.PurchaseOrderHeader + PurchaseOrderDetail.

CREATE OR REPLACE TABLE fact_purchase_order_detail AS
WITH h AS (
    SELECT * FROM oltp.Purchasing.PurchaseOrderHeader
),
d AS (
    SELECT * FROM oltp.Purchasing.PurchaseOrderDetail
),
x AS (
    SELECT
        d.*,
        h.RevisionNumber,
        h.Status,
        h.EmployeeID,
        h.VendorID,
        h.ShipMethodID,
        h.OrderDate,
        h.ShipDate,
        h.Freight,
        h.TaxAmt,
        SUM(d.LineTotal) OVER (PARTITION BY d.PurchaseOrderID) AS order_line_total
    FROM d
    JOIN h USING (PurchaseOrderID)
)
SELECT
    row_number() OVER (ORDER BY PurchaseOrderID, PurchaseOrderDetailID) AS order_detail_sk,
    PurchaseOrderID AS purchase_order_id,
    PurchaseOrderDetailID AS purchase_order_detail_id,
    VendorID AS vendor_id,
    ShipMethodID AS ship_method_id,
    EmployeeID AS employee_id,
    CASE Status WHEN 1 THEN 'Pending'
                WHEN 2 THEN 'Approved'
                WHEN 3 THEN 'Rejected'
                WHEN 4 THEN 'Complete' END AS status,
    CAST(strftime(OrderDate, '%Y%m%d') AS INTEGER) AS order_date_key,
    CAST(strftime(ShipDate, '%Y%m%d') AS INTEGER) AS ship_date_key,
    RevisionNumber AS revision_number,
    CAST(strftime(DueDate, '%Y%m%d') AS INTEGER) AS due_date_key,
    p.product_sk,
    OrderQty AS order_qty,
    UnitPrice AS unit_price,
    LineTotal AS line_total,
    ReceivedQty AS received_qty,
    RejectedQty AS rejected_qty,
    StockedQty AS stocked_qty,
    -- Header-level amounts allocated to the line by its share of LineTotal.
    CASE WHEN order_line_total = 0 THEN 0
         ELSE CAST(ROUND(Freight * LineTotal / order_line_total, 4) AS DECIMAL(19,4))
    END AS freight_allocated,
    CASE WHEN order_line_total = 0 THEN 0
         ELSE CAST(ROUND(TaxAmt * LineTotal / order_line_total, 4) AS DECIMAL(19,4))
    END AS tax_amt_allocated
FROM x
LEFT JOIN dim_product p ON p.product_id = x.ProductID;

-- Self-check: grain, dimension coverage, and allocated vs header totals.
SELECT
    (SELECT count(*) FROM fact_purchase_order_detail) AS fact_rows,
    (SELECT count(DISTINCT order_detail_sk) FROM fact_purchase_order_detail) AS distinct_sk,
    (SELECT count(DISTINCT (purchase_order_id, purchase_order_detail_id))
       FROM fact_purchase_order_detail) AS distinct_grain,
    (SELECT count(*) FROM fact_purchase_order_detail f
      ANTI JOIN dim_vendor d ON f.vendor_id = d.business_entity_id) AS vendor_orphans,
    (SELECT count(*) FROM fact_purchase_order_detail f
      ANTI JOIN dim_ship_method d ON f.ship_method_id = d.ship_method_id) AS ship_orphans,
    (SELECT count(*) FROM fact_purchase_order_detail f
      ANTI JOIN dim_employee d ON f.employee_id = d.business_entity_id) AS employee_orphans,
    (SELECT sum(freight_allocated) FROM fact_purchase_order_detail) AS freight_allocated,
    (SELECT sum(Freight) FROM oltp.Purchasing.PurchaseOrderHeader) AS freight_header,
    (SELECT sum(tax_amt_allocated) FROM fact_purchase_order_detail) AS tax_allocated,
    (SELECT sum(TaxAmt) FROM oltp.Purchasing.PurchaseOrderHeader) AS tax_header;
