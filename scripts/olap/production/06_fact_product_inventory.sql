-- fact_product_inventory
-- Grain: one row per product in a location, shelf and bin.

CREATE OR REPLACE TABLE fact_product_inventory AS
SELECT
    row_number() OVER (ORDER BY i.ProductID, i.LocationID, i.Shelf, i.Bin) AS product_inventory_sk,
    p.product_sk,
    l.location_sk,
    i.Shelf AS shelf,
    i.Bin AS bin,
    i.Quantity AS quantity
FROM oltp.Production.ProductInventory i
LEFT JOIN dim_product p ON p.product_id = i.ProductID
LEFT JOIN dim_location l ON l.location_id = i.LocationID;
