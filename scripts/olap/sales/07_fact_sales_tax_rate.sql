-- fact_sales_tax_rate
-- Grain: the sales tax rate for each state province.

CREATE OR REPLACE TABLE fact_sales_tax_rate AS
SELECT
    row_number() OVER (ORDER BY r.SalesTaxRateID) AS sales_tax_rate_sk,
    r.SalesTaxRateID AS sales_tax_rate_id,
    sp.state_province_sk,
    r.TaxType AS tax_type,
    r.Name AS name,
    r.TaxRate AS tax_rate
FROM oltp.Sales.SalesTaxRate r
LEFT JOIN dim_state_province sp ON sp.state_province_id = r.StateProvinceID;
