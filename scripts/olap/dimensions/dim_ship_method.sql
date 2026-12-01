-- dim_ship_method: one row per Purchasing.ShipMethod.
-- Shared by the sales and purchasing facts.
-- Source: oltp.Purchasing.ShipMethod.

CREATE OR REPLACE TABLE dim_ship_method AS
SELECT row_number() OVER (ORDER BY ShipMethodID) AS ship_method_sk,
       ShipMethodID AS ship_method_id,
       Name AS name,
       ShipBase AS ship_base,
       ShipRate AS ship_rate
FROM oltp.Purchasing.ShipMethod;
