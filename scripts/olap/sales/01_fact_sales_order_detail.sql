-- fact_sales_order_detail
-- Grain: one row per Sales.SalesOrderDetail line.
-- Header tax and freight are allocated to each line by its share of LineTotal;
-- total_due = LineTotal + allocated tax + allocated freight.
-- Dimensions: dim_customer, dim_employee (salesperson), dim_territory,
-- dim_address (bill to / ship to), dim_ship_method, dim_credit_card,
-- dim_currency_rate, dim_product, dim_special_offer, dim_date (order/due/ship).
-- Source: oltp.Sales.SalesOrderHeader + SalesOrderDetail.

CREATE OR REPLACE TABLE fact_sales_order_detail AS
WITH h AS (
    SELECT * FROM oltp.Sales.SalesOrderHeader
),
d AS (
    SELECT * FROM oltp.Sales.SalesOrderDetail
),
x AS (
    SELECT
        d.*,
        h.CustomerID,
        h.SalesPersonID,
        h.TerritoryID,
        h.BillToAddressID,
        h.ShipToAddressID,
        h.ShipMethodID,
        h.CreditCardID,
        h.CurrencyRateID,
        h.OrderDate,
        h.DueDate,
        h.ShipDate,
        h.Status,
        h.OnlineOrderFlag,
        h.TaxAmt,
        h.Freight,
        SUM(d.LineTotal) OVER (PARTITION BY d.SalesOrderID) AS order_line_total
    FROM d
    JOIN h USING (SalesOrderID)
)
SELECT
    row_number() OVER (ORDER BY SalesOrderID, SalesOrderDetailID) AS order_detail_sk,
    SalesOrderID AS sales_order_id,
    SalesOrderDetailID AS sales_order_detail_id,
    c.customer_sk,
    e.employee_sk AS salesperson_sk,
    t.territory_sk,
    ba.address_sk AS bill_to_address_sk,
    sa.address_sk AS ship_to_address_sk,
    sm.ship_method_sk,
    cc.credit_card_sk,
    cr.currency_rate_sk,
    p.product_sk,
    so.special_offer_sk,
    CAST(strftime(OrderDate, '%Y%m%d') AS INTEGER) AS order_date_key,
    CAST(strftime(DueDate, '%Y%m%d') AS INTEGER) AS due_date_key,
    CAST(strftime(ShipDate, '%Y%m%d') AS INTEGER) AS ship_date_key,
    Status AS status,
    OnlineOrderFlag AS online_order_flag,
    OrderQty AS order_qty,
    UnitPrice AS unit_price,
    UnitPriceDiscount AS unit_price_discount,
    LineTotal AS line_total,
    CASE WHEN order_line_total = 0 THEN 0
         ELSE CAST(ROUND(TaxAmt * LineTotal / order_line_total, 4) AS DECIMAL(19,4))
    END AS tax_amt_allocated,
    CASE WHEN order_line_total = 0 THEN 0
         ELSE CAST(ROUND(Freight * LineTotal / order_line_total, 4) AS DECIMAL(19,4))
    END AS freight_allocated,
    CAST(
        LineTotal
        + CASE WHEN order_line_total = 0 THEN 0
               ELSE ROUND(TaxAmt * LineTotal / order_line_total, 4) END
        + CASE WHEN order_line_total = 0 THEN 0
               ELSE ROUND(Freight * LineTotal / order_line_total, 4) END
    AS DECIMAL(19,4)) AS total_due
FROM x
LEFT JOIN dim_customer c ON c.customer_id = x.CustomerID
LEFT JOIN dim_employee e ON e.business_entity_id = x.SalesPersonID
LEFT JOIN dim_territory t ON t.territory_id = x.TerritoryID
LEFT JOIN dim_address ba ON ba.address_id = x.BillToAddressID
LEFT JOIN dim_address sa ON sa.address_id = x.ShipToAddressID
LEFT JOIN dim_ship_method sm ON sm.ship_method_id = x.ShipMethodID
LEFT JOIN dim_credit_card cc ON cc.credit_card_id = x.CreditCardID
LEFT JOIN dim_currency_rate cr ON cr.currency_rate_id = x.CurrencyRateID
LEFT JOIN dim_product p ON p.product_id = x.ProductID
LEFT JOIN dim_special_offer so ON so.special_offer_id = x.SpecialOfferID;

-- Self-check: grain, dimension coverage, and allocated vs header totals.
SELECT
    (SELECT count(*) FROM fact_sales_order_detail) AS fact_rows,
    (SELECT count(DISTINCT order_detail_sk) FROM fact_sales_order_detail) AS distinct_sk,
    (SELECT count(DISTINCT (sales_order_id, sales_order_detail_id))
       FROM fact_sales_order_detail) AS distinct_grain,
    (SELECT count(*) FROM fact_sales_order_detail WHERE customer_sk IS NULL) AS customer_nulls,
    (SELECT count(*) FROM fact_sales_order_detail WHERE salesperson_sk IS NULL) AS salesperson_nulls,
    (SELECT count(*) FROM fact_sales_order_detail WHERE territory_sk IS NULL) AS territory_nulls,
    (SELECT count(*) FROM fact_sales_order_detail WHERE product_sk IS NULL) AS product_nulls,
    (SELECT count(*) FROM fact_sales_order_detail WHERE special_offer_sk IS NULL) AS offer_nulls,
    (SELECT count(*) FROM fact_sales_order_detail WHERE credit_card_sk IS NULL) AS credit_card_nulls,
    (SELECT count(*) FROM fact_sales_order_detail WHERE currency_rate_sk IS NULL) AS currency_rate_nulls,
    (SELECT sum(tax_amt_allocated) FROM fact_sales_order_detail) AS tax_allocated,
    (SELECT sum(TaxAmt) FROM oltp.Sales.SalesOrderHeader) AS tax_header,
    (SELECT sum(freight_allocated) FROM fact_sales_order_detail) AS freight_allocated,
    (SELECT sum(Freight) FROM oltp.Sales.SalesOrderHeader) AS freight_header,
    (SELECT sum(total_due) FROM fact_sales_order_detail) AS total_due_fact,
    (SELECT sum(TotalDue) FROM oltp.Sales.SalesOrderHeader) AS total_due_header;
