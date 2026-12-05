-- dim_address: one row per Person.Address.
-- State/province and territory attributes flattened onto the address row.
-- Source: oltp.Person.Address (+ StateProvince, Sales.SalesTerritory).

CREATE OR REPLACE TABLE dim_address AS
SELECT row_number() OVER (ORDER BY a.AddressID) AS address_sk,
       a.AddressID AS address_id,
       a.AddressLine1 AS address_line1,
       a.AddressLine2 AS address_line2,
       a.City AS city,
       sp.StateProvinceID AS state_province_id,
       sp.StateProvinceCode AS state_province_code,
       sp.CountryRegionCode AS country_region_code,
       sp.IsOnlyStateProvinceFlag AS is_only_state_province_flag,
       sp.Name AS state_province_name,
       a.PostalCode AS postal_code,
       a.SpatialLocation AS spatial_location,
       t.TerritoryID AS territory_id,
       t.Name AS territory_name,
       t.CountryRegionCode AS territory_country_region_code,
       t."Group" AS territory_group,
       t.SalesYTD AS sales_ytd,
       t.SalesLastYear AS sales_last_year
FROM oltp.Person.Address a
JOIN oltp.Person.StateProvince sp ON sp.StateProvinceID = a.StateProvinceID
JOIN oltp.Sales.SalesTerritory t ON t.TerritoryID = sp.TerritoryID;
