-- dim_unit_measure
-- Grain: one row per Production.UnitMeasure.

CREATE OR REPLACE TABLE dim_unit_measure AS
SELECT row_number() OVER (ORDER BY UnitMeasureCode) AS unit_measure_sk,
       UnitMeasureCode AS unit_measure_code,
       Name AS name
FROM oltp.Production.UnitMeasure;
