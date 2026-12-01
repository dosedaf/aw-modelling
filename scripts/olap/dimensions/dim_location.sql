-- dim_location
-- Grain: one row per Production.Location.

CREATE OR REPLACE TABLE dim_location AS
SELECT row_number() OVER (ORDER BY LocationID) AS location_sk,
       LocationID AS location_id,
       Name AS name,
       CostRate AS cost_rate,
       Availability AS availability
FROM oltp.Production.Location;
