# fact_sales_order_transaction_history

## Grain

A transaction history record of a customer buying a specific product from a salesperson.

## Dimensions

| column | role |
|---|---|
| transaction_id | natural key |
| sales_order_transaction_sk | surrogate key, generated, primary key |
| product_sk | SalesOrderDetail.ProductID / TransactionHistory.ProductID → dim_product |
| transaction_date_key | TransactionDate → dim_date, combined with the order date, same date dimension |
| customer_sk | SalesOrderHeader.CustomerID → dim_customer |
| salesperson_sk | SalesOrderHeader.SalesPersonID → dim_employee |
| territory_sk | SalesOrderHeader.TerritoryID → dim_territory |
| bill_to_address_sk | SalesOrderHeader.BillToAddressID → dim_address |
| ship_to_address_sk | SalesOrderHeader.ShipToAddressID → dim_address |
| ship_method_sk | SalesOrderHeader.ShipMethodID → dim_ship_method |
| credit_card_sk | SalesOrderHeader.CreditCardID → dim_credit_card |
| currency_rate_sk | SalesOrderHeader.CurrencyRateID → dim_currency_rate |
| special_offer_sk | SalesOrderDetail.SpecialOfferID → dim_special_offer |
| due_date_key | SalesOrderHeader.DueDate → dim_date |
| ship_date_key | SalesOrderHeader.ShipDate → dim_date |
| reference_order_id | used to join, dropped afterwards |
| reference_order_line_id | used to join, dropped afterwards |

## Measures

| column |
|---|
| quantity |
| actual_cost |

## Dropped

- modified_date
- reference_order_id
- reference_order_line_id
- transaction_type: dropped because it is not needed anymore.

## Notes

- All dimensions are imported from the source tables, SalesOrderHeader and SalesOrderDetail, not from `fact_sales_order_detail`.
- The dimension list matches the sales order fact: customer, salesperson, territory, bill to address, ship to address, ship method, credit card, currency rate, product, special offer, transaction date, due date, ship date.
- Order date and transaction date share the same date dimension, so they are combined into one date key.

## Fact table

`fact_sales_order_transaction_history` — built: 121,317 rows.

| column | source |
|---|---|
| sales_order_transaction_sk | generated |
| transaction_id | TransactionHistory / TransactionHistoryArchive |
| product_sk | TransactionHistory.ProductID → dim_product |
| transaction_date_key | TransactionDate → dim_date |
| customer_sk | SalesOrderHeader.CustomerID → dim_customer |
| salesperson_sk | SalesOrderHeader.SalesPersonID → dim_employee |
| territory_sk | SalesOrderHeader.TerritoryID → dim_territory |
| bill_to_address_sk | SalesOrderHeader.BillToAddressID → dim_address |
| ship_to_address_sk | SalesOrderHeader.ShipToAddressID → dim_address |
| ship_method_sk | SalesOrderHeader.ShipMethodID → dim_ship_method |
| credit_card_sk | SalesOrderHeader.CreditCardID → dim_credit_card |
| currency_rate_sk | SalesOrderHeader.CurrencyRateID → dim_currency_rate |
| special_offer_sk | SalesOrderDetail.SpecialOfferID → dim_special_offer |
| due_date_key | SalesOrderHeader.DueDate → dim_date |
| ship_date_key | SalesOrderHeader.ShipDate → dim_date |
| quantity | TransactionHistory.Quantity |
| actual_cost | TransactionHistory.ActualCost |

Checks: 121,317 rows, 0 customer nulls, 0 product nulls, 0 detail nulls, quantity 274,914, actual_cost 62,401,158.4186.

The line is matched with `row_number() over (partition by SalesOrderID order by SalesOrderDetailID)`.

## Related

- `reasoning/struggles.md` for the subtype and drill-across resolution.
- `reasoning/session_2026-12-01_transaction_history_drill_across.md` for the raw session capture.
