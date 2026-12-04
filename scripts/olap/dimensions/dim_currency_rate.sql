-- dim_currency_rate
-- Grain: one row per Sales.CurrencyRate.
-- Adds the currency name and the country region names of the to currency.
-- Region names are aggregated so the grain does not fan out (EUR maps to 12 regions).

CREATE OR REPLACE TABLE dim_currency_rate AS
WITH base AS (
    SELECT row_number() OVER (ORDER BY CurrencyRateID) AS currency_rate_sk,
           CurrencyRateID AS currency_rate_id,
           CurrencyRateDate AS currency_rate_date,
           FromCurrencyCode AS from_currency_code,
           ToCurrencyCode AS to_currency_code,
           AverageRate AS average_rate,
           EndOfDayRate AS end_of_day_rate,
           CAST(strftime(CurrencyRateDate, '%Y%m%d') AS INTEGER) AS currency_rate_date_key
    FROM oltp.Sales.CurrencyRate
),
regions AS (
    SELECT crc.CurrencyCode,
           string_agg(cr.Name, ', ' ORDER BY crc.CountryRegionCode) AS country_region_name
    FROM oltp.Sales.CountryRegionCurrency crc
    JOIN oltp.Person.CountryRegion cr ON cr.CountryRegionCode = crc.CountryRegionCode
    GROUP BY 1
)
SELECT b.*,
       cu.Name AS currency_name,
       rg.country_region_name
FROM base b
LEFT JOIN oltp.Sales.Currency cu ON cu.CurrencyCode = b.to_currency_code
LEFT JOIN regions rg ON rg.CurrencyCode = b.to_currency_code;
