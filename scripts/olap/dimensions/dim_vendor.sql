-- dim_vendor: one row per Purchasing.Vendor.
-- Source: oltp.Purchasing.Vendor.

CREATE OR REPLACE TABLE dim_vendor AS
SELECT row_number() OVER (ORDER BY BusinessEntityID) AS vendor_sk,
       BusinessEntityID AS business_entity_id,
       AccountNumber AS account_number,
       Name AS name,
       CreditRating AS credit_rating,
       PreferredVendorStatus AS preferred_vendor_status,
       ActiveFlag AS active_flag
FROM oltp.Purchasing.Vendor;
