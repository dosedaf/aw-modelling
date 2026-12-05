-- fact_sales_order_reason
-- Grain: one row per sales order and sales reason.
-- Factless fact table. Header context is imported from SalesOrderHeader at ETL time.

CREATE OR REPLACE TABLE fact_sales_order_reason AS
SELECT
    row_number() OVER (ORDER BY r.SalesOrderID, r.SalesReasonID) AS sales_order_reason_sk,
    r.SalesOrderID AS sales_order_id,
    d.sales_reason_sk,
    c.customer_sk,
    e.employee_sk AS employee_sk,
    t.territory_sk,
    ba.address_sk AS bill_to_address_sk,
    sa.address_sk AS ship_to_address_sk,
    sm.ship_method_sk,
    cc.credit_card_sk,
    cr.currency_rate_sk,
    CAST(strftime(h.OrderDate, '%Y%m%d') AS INTEGER) AS order_date_key,
    CAST(strftime(h.DueDate, '%Y%m%d') AS INTEGER) AS due_date_key,
    CAST(strftime(h.ShipDate, '%Y%m%d') AS INTEGER) AS ship_date_key
FROM oltp.Sales.SalesOrderHeaderSalesReason r
JOIN oltp.Sales.SalesOrderHeader h ON h.SalesOrderID = r.SalesOrderID
LEFT JOIN dim_sales_reason d ON d.sales_reason_id = r.SalesReasonID
LEFT JOIN dim_customer c ON c.customer_id = h.CustomerID
LEFT JOIN dim_employee e ON e.business_entity_id = h.SalesPersonID
LEFT JOIN dim_territory t ON t.territory_id = h.TerritoryID
LEFT JOIN dim_address ba ON ba.address_id = h.BillToAddressID
LEFT JOIN dim_address sa ON sa.address_id = h.ShipToAddressID
LEFT JOIN dim_ship_method sm ON sm.ship_method_id = h.ShipMethodID
LEFT JOIN dim_credit_card cc ON cc.credit_card_id = h.CreditCardID
LEFT JOIN dim_currency_rate cr ON cr.currency_rate_id = h.CurrencyRateID;
