-- fact_sales_order_transaction_history
-- Grain: one row per S transaction record, at the sales order line it belongs to.
-- Source is both TransactionHistory and TransactionHistoryArchive (identical schema).
-- Dimensions: dim_product, dim_customer, dim_employee (salesperson),
-- dim_territory, dim_address (bill to / ship to), dim_ship_method,
-- dim_credit_card, dim_currency_rate, dim_special_offer, dim_date (transaction/due/ship).

CREATE OR REPLACE TABLE fact_sales_order_transaction_history AS
WITH tx AS (
    SELECT * FROM oltp.Production.TransactionHistory WHERE TransactionType = 'S'
    UNION ALL
    SELECT * FROM oltp.Production.TransactionHistoryArchive WHERE TransactionType = 'S'
),
d AS (
    SELECT *,
           row_number() OVER (PARTITION BY SalesOrderID ORDER BY SalesOrderDetailID) AS line_no
    FROM oltp.Sales.SalesOrderDetail
)
SELECT
    row_number() OVER (ORDER BY t.TransactionID) AS sales_order_transaction_sk,
    t.TransactionID AS transaction_id,
    p.product_sk,
    CAST(strftime(t.TransactionDate, '%Y%m%d') AS INTEGER) AS transaction_date_key,
    c.customer_sk,
    e.employee_sk AS salesperson_sk,
    tr.territory_sk,
    ba.address_sk AS bill_to_address_sk,
    sa.address_sk AS ship_to_address_sk,
    sm.ship_method_sk,
    cc.credit_card_sk,
    cr.currency_rate_sk,
    so.special_offer_sk,
    CAST(strftime(h.DueDate, '%Y%m%d') AS INTEGER) AS due_date_key,
    CAST(strftime(h.ShipDate, '%Y%m%d') AS INTEGER) AS ship_date_key,
    t.Quantity AS quantity,
    t.ActualCost AS actual_cost
FROM tx t
LEFT JOIN oltp.Sales.SalesOrderHeader h ON h.SalesOrderID = t.ReferenceOrderID
LEFT JOIN d ON d.SalesOrderID = t.ReferenceOrderID AND d.line_no = t.ReferenceOrderLineID
LEFT JOIN dim_product p ON p.product_id = t.ProductID
LEFT JOIN dim_customer c ON c.customer_id = h.CustomerID
LEFT JOIN dim_employee e ON e.business_entity_id = h.SalesPersonID
LEFT JOIN dim_territory tr ON tr.territory_id = h.TerritoryID
LEFT JOIN dim_address ba ON ba.address_id = h.BillToAddressID
LEFT JOIN dim_address sa ON sa.address_id = h.ShipToAddressID
LEFT JOIN dim_ship_method sm ON sm.ship_method_id = h.ShipMethodID
LEFT JOIN dim_credit_card cc ON cc.credit_card_id = h.CreditCardID
LEFT JOIN dim_currency_rate cr ON cr.currency_rate_id = h.CurrencyRateID
LEFT JOIN dim_special_offer so ON so.special_offer_id = d.SpecialOfferID;

-- Self-check: grain, join coverage.
SELECT
    (SELECT count(*) FROM fact_sales_order_transaction_history) AS fact_rows,
    (SELECT count(DISTINCT sales_order_transaction_sk) FROM fact_sales_order_transaction_history) AS distinct_sk,
    (SELECT count(DISTINCT transaction_id) FROM fact_sales_order_transaction_history) AS distinct_transaction_id,
    (SELECT count(*) FROM fact_sales_order_transaction_history WHERE customer_sk IS NULL) AS customer_nulls,
    (SELECT count(*) FROM fact_sales_order_transaction_history WHERE product_sk IS NULL) AS product_nulls,
    (SELECT count(*) FROM fact_sales_order_transaction_history WHERE due_date_key IS NULL) AS detail_nulls,
    (SELECT sum(quantity) FROM fact_sales_order_transaction_history) AS quantity,
    (SELECT sum(actual_cost) FROM fact_sales_order_transaction_history) AS actual_cost;
