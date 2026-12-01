-- Build db/aw-olap.duckdb from db/oltp.duckdb.
--
--   make olap
--
-- Run with the DuckDB UI stopped: the UI holds a write lock on the target.
-- The script is idempotent; CREATE OR REPLACE rebuilds the tables in place.
-- Source is attached read-only, so the OLTP database is never modified.
-- All table and column names in the OLAP layer are snake_case.

ATTACH 'db/oltp.duckdb' AS oltp (READ_ONLY);

CREATE OR REPLACE TABLE dim_ship_method AS
SELECT row_number() OVER (ORDER BY ShipMethodID) AS ship_method_sk,
       ShipMethodID AS ship_method_id,
       Name AS name,
       ShipBase AS ship_base,
       ShipRate AS ship_rate
FROM oltp.Purchasing.ShipMethod;

CREATE OR REPLACE TABLE dim_vendor AS
SELECT row_number() OVER (ORDER BY BusinessEntityID) AS vendor_sk,
       BusinessEntityID AS business_entity_id,
       AccountNumber AS account_number,
       Name AS name,
       CreditRating AS credit_rating,
       PreferredVendorStatus AS preferred_vendor_status,
       ActiveFlag AS active_flag
FROM oltp.Purchasing.Vendor;

CREATE OR REPLACE TABLE dim_employee AS
SELECT row_number() OVER (ORDER BY e.BusinessEntityID) AS employee_sk,
       e.BusinessEntityID AS business_entity_id,
       e.OrganizationNode AS organization_node,
       e.OrganizationLevel AS organization_level,
       e.JobTitle AS job_title,
       e.BirthDate AS birth_date,
       e.MaritalStatus AS marital_status,
       e.Gender AS gender,
       e.HireDate AS hire_date,
       e.SalariedFlag AS salaried_flag,
       e.VacationHours AS vacation_hours,
       e.SickLeaveHours AS sick_leave_hours,
       e.CurrentFlag AS current_flag,
       p.FirstName AS first_name,
       p.LastName AS last_name,
       p.Title AS title,
       p.EmailPromotion AS email_promotion,
       p.PersonType AS person_type
FROM oltp.HumanResources.Employee e
JOIN oltp.Person.Person p ON p.BusinessEntityID = e.BusinessEntityID;

CREATE OR REPLACE TABLE dim_product AS
SELECT row_number() OVER (ORDER BY p.ProductID) AS product_sk,
       p.ProductID AS product_id,
       p.Name AS name,
       p.MakeFlag AS make_flag,
       p.FinishedGoodsFlag AS finished_goods_flag,
       p.Color AS color,
       p.SafetyStockLevel AS safety_stock_level,
       p.ReorderPoint AS reorder_point,
       p.StandardCost AS standard_cost,
       p.ListPrice AS list_price,
       p.Size AS size,
       p.SizeUnitMeasureCode AS size_unit_measure_code,
       p.WeightUnitMeasureCode AS weight_unit_measure_code,
       p.Weight AS weight,
       p.DaysToManufacture AS days_to_manufacture,
       p.ProductLine AS product_line,
       p.Class AS class,
       p.Style AS style,
       sc.Name AS subcategory_name,
       pc.Name AS category_name,
       pm.Name AS model_name,
       CAST(strftime(p.SellStartDate, '%Y%m%d') AS INTEGER) AS sell_start_date_key,
       CAST(strftime(p.SellEndDate, '%Y%m%d') AS INTEGER) AS sell_end_date_key,
       CAST(strftime(p.DiscontinuedDate, '%Y%m%d') AS INTEGER) AS discontinued_date_key
FROM oltp.Production.Product p
LEFT JOIN oltp.Production.ProductSubcategory sc ON sc.ProductSubcategoryID = p.ProductSubcategoryID
LEFT JOIN oltp.Production.ProductCategory pc ON pc.ProductCategoryID = sc.ProductCategoryID
LEFT JOIN oltp.Production.ProductModel pm ON pm.ProductModelID = p.ProductModelID;

CREATE OR REPLACE TABLE dim_date AS
SELECT CAST(strftime(d, '%Y%m%d') AS INTEGER) AS date_key,
       d::DATE AS date,
       year(d) AS year,
       quarter(d) AS quarter,
       month(d) AS month,
       day(d) AS day,
       dayname(d) AS day_of_week,
       isodow(d) >= 6 AS is_weekend
FROM generate_series(DATE '2005-01-01', DATE '2026-12-31', INTERVAL 1 DAY) AS t(d);

CREATE OR REPLACE TABLE dim_customer AS
SELECT row_number() OVER (ORDER BY c.CustomerID) AS customer_sk,
       c.CustomerID AS customer_id,
       c.PersonID AS person_id,
       p.FirstName AS first_name,
       p.LastName AS last_name,
       p.Title AS title,
       p.PersonType AS person_type,
       p.EmailPromotion AS email_promotion,
       s.Name AS store_name
FROM oltp.Sales.Customer c
LEFT JOIN oltp.Person.Person p ON p.BusinessEntityID = c.PersonID
LEFT JOIN oltp.Sales.Store s ON s.BusinessEntityID = c.StoreID;

CREATE OR REPLACE TABLE dim_territory AS
SELECT row_number() OVER (ORDER BY TerritoryID) AS territory_sk,
       TerritoryID AS territory_id,
       Name AS name,
       CountryRegionCode AS country_region_code,
       "Group" AS territory_group,
       SalesYTD AS sales_ytd,
       SalesLastYear AS sales_last_year
FROM oltp.Sales.SalesTerritory;

CREATE OR REPLACE TABLE dim_address AS
SELECT row_number() OVER (ORDER BY a.AddressID) AS address_sk,
       a.AddressID AS address_id,
       a.AddressLine1 AS address_line1,
       a.AddressLine2 AS address_line2,
       a.City AS city,
       sp.StateProvinceCode AS state_province_code,
       sp.CountryRegionCode AS country_region_code,
       sp.IsOnlyStateProvinceFlag AS is_only_state_province_flag,
       sp.Name AS state_province_name,
       a.PostalCode AS postal_code,
       a.SpatialLocation AS spatial_location,
       t.Name AS territory_name,
       t.CountryRegionCode AS territory_country_region_code,
       t."Group" AS territory_group,
       t.SalesYTD AS sales_ytd,
       t.SalesLastYear AS sales_last_year
FROM oltp.Person.Address a
JOIN oltp.Person.StateProvince sp ON sp.StateProvinceID = a.StateProvinceID
JOIN oltp.Sales.SalesTerritory t ON t.TerritoryID = sp.TerritoryID;

CREATE OR REPLACE TABLE dim_credit_card AS
SELECT row_number() OVER (ORDER BY CreditCardID) AS credit_card_sk,
       CreditCardID AS credit_card_id,
       CardType AS card_type,
       CardNumber AS card_number,
       ExpMonth AS exp_month,
       ExpYear AS exp_year
FROM oltp.Sales.CreditCard;

CREATE OR REPLACE TABLE dim_currency_rate AS
SELECT row_number() OVER (ORDER BY CurrencyRateID) AS currency_rate_sk,
       CurrencyRateID AS currency_rate_id,
       CurrencyRateDate AS currency_rate_date,
       FromCurrencyCode AS from_currency_code,
       ToCurrencyCode AS to_currency_code,
       AverageRate AS average_rate,
       EndOfDayRate AS end_of_day_rate,
       CAST(strftime(CurrencyRateDate, '%Y%m%d') AS INTEGER) AS currency_rate_date_key
FROM oltp.Sales.CurrencyRate;

CREATE OR REPLACE TABLE dim_special_offer AS
SELECT row_number() OVER (ORDER BY SpecialOfferID) AS special_offer_sk,
       SpecialOfferID AS special_offer_id,
       Description AS description,
       DiscountPct AS discount_pct,
       Type AS type,
       Category AS category,
       CAST(strftime(StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
       CAST(strftime(EndDate, '%Y%m%d') AS INTEGER) AS end_date_key,
       MinQty AS min_qty,
       MaxQty AS max_qty
FROM oltp.Sales.SpecialOffer;

CREATE OR REPLACE TABLE dim_scrap_reason AS
SELECT row_number() OVER (ORDER BY ScrapReasonID) AS scrap_reason_sk,
       ScrapReasonID AS scrap_reason_id,
       Name AS name
FROM oltp.Production.ScrapReason;

-- Grain: one row per Production.WorkOrder (one work order on one product).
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

-- Grain: one row per P transaction record, at the purchase order line it belongs to.
-- Source is both TransactionHistory and TransactionHistoryArchive (identical schema).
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

-- Grain: one row per Purchasing.PurchaseOrderDetail row
-- (one purchase order line = one product on one order).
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
    ProductID AS product_id,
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
FROM x;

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

-- Grain: one row per Sales.SalesOrderDetail line.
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


-- Grain: one row per S transaction record, at the sales order line it belongs to.
-- Source is both TransactionHistory and TransactionHistoryArchive (identical schema).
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

DETACH oltp;
