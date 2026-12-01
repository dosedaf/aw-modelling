-- dim_credit_card: one row per Sales.CreditCard.
-- Source: oltp.Sales.CreditCard.

CREATE OR REPLACE TABLE dim_credit_card AS
SELECT row_number() OVER (ORDER BY CreditCardID) AS credit_card_sk,
       CreditCardID AS credit_card_id,
       CardType AS card_type,
       CardNumber AS card_number,
       ExpMonth AS exp_month,
       ExpYear AS exp_year
FROM oltp.Sales.CreditCard;
