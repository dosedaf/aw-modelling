-- dim_date: one row per calendar day, 2005-01-01 to 2026-12-31.
-- Grain: one row per date. Key is YYYYMMDD as an integer.
-- Source: generated series, not oltp.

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
