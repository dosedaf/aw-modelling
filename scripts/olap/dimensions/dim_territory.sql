-- dim_territory: one row per Sales.SalesTerritory.
-- CostYTD / CostLastYear dropped (all zero).
-- Source: oltp.Sales.SalesTerritory.

CREATE OR REPLACE TABLE dim_territory AS
SELECT row_number() OVER (ORDER BY TerritoryID) AS territory_sk,
       TerritoryID AS territory_id,
       Name AS name,
       CountryRegionCode AS country_region_code,
       "Group" AS territory_group,
       SalesYTD AS sales_ytd,
       SalesLastYear AS sales_last_year
FROM oltp.Sales.SalesTerritory;
