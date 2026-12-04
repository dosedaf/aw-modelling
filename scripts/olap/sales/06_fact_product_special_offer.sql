-- fact_product_special_offer
-- Grain: one row per special offer on a specific product.
-- Factless fact table: no measures.

CREATE OR REPLACE TABLE fact_product_special_offer AS
SELECT
    row_number() OVER (ORDER BY sop.ProductID, sop.SpecialOfferID) AS product_special_offer_sk,
    p.product_sk,
    s.special_offer_sk
FROM oltp.Sales.SpecialOfferProduct sop
LEFT JOIN dim_product p ON p.product_id = sop.ProductID
LEFT JOIN dim_special_offer s ON s.special_offer_id = sop.SpecialOfferID;
