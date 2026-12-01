-- dim_product: one row per Production.Product.
-- subcategory/category/model names flattened; sell start/end and discontinued
-- dates snowflaked to dim_date.
-- Source: oltp.Production.Product (+ ProductSubcategory, ProductCategory, ProductModel).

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
