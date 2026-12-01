-- dim_customer: one row per Sales.Customer.
-- Person attributes and store name flattened onto the customer row.
-- Source: oltp.Sales.Customer (+ Person.Person, Sales.Store).

CREATE OR REPLACE TABLE dim_customer AS
SELECT row_number() OVER (ORDER BY c.CustomerID) AS customer_sk,
       c.CustomerID AS customer_id,
       c.PersonID AS person_id,
       p.FirstName AS first_name,
       p.LastName AS last_name,
       p.Title AS title,
       p.PersonType AS person_type,
       p.EmailPromotion AS email_promotion,
       s.Name AS store_name
FROM oltp.Sales.Customer c
LEFT JOIN oltp.Person.Person p ON p.BusinessEntityID = c.PersonID
LEFT JOIN oltp.Sales.Store s ON s.BusinessEntityID = c.StoreID;
