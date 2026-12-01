-- dim_currency_rate: one row per Sales.CurrencyRate.
-- The rate date is snowflaked to dim_date via currency_rate_date_key.
-- Source: oltp.Sales.CurrencyRate.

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
