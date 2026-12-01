-- dim_special_offer: one row per Sales.SpecialOffer.
-- Start/end dates are snowflaked to dim_date.
-- Source: oltp.Sales.SpecialOffer.

CREATE OR REPLACE TABLE dim_special_offer AS
SELECT row_number() OVER (ORDER BY SpecialOfferID) AS special_offer_sk,
       SpecialOfferID AS special_offer_id,
       Description AS description,
       DiscountPct AS discount_pct,
       Type AS type,
       Category AS category,
       CAST(strftime(StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
       CAST(strftime(EndDate, '%Y%m%d') AS INTEGER) AS end_date_key,
       MinQty AS min_qty,
       MaxQty AS max_qty
FROM oltp.Sales.SpecialOffer;
