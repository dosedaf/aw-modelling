-- dim_scrap_reason: one row per Production.ScrapReason.
-- Source: oltp.Production.ScrapReason.

CREATE OR REPLACE TABLE dim_scrap_reason AS
SELECT row_number() OVER (ORDER BY ScrapReasonID) AS scrap_reason_sk,
       ScrapReasonID AS scrap_reason_id,
       Name AS name
FROM oltp.Production.ScrapReason;
