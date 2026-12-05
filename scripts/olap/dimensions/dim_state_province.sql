-- dim_state_province
-- Grain: one row per Person.StateProvince.
-- Territory attributes are flattened into the state dimension (fixed 1:N, 10 territories).

CREATE OR REPLACE TABLE dim_state_province AS
SELECT row_number() OVER (ORDER BY sp.StateProvinceID) AS state_province_sk,
       sp.StateProvinceID AS state_province_id,
       sp.StateProvinceCode AS state_province_code,
       sp.CountryRegionCode AS country_region_code,
       sp.IsOnlyStateProvinceFlag AS is_only_state_province_flag,
       sp.Name AS name,
       sp.TerritoryID AS territory_id,
       t.Name AS territory_name,
       t."Group" AS territory_group,
       t.CountryRegionCode AS territory_country_region_code
FROM oltp.Person.StateProvince sp
LEFT JOIN oltp.Sales.SalesTerritory t ON t.TerritoryID = sp.TerritoryID;
