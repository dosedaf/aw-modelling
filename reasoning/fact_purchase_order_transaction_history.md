# fact_purchase_order_transaction_history

## Grain

One row represents a transaction history record of an employee buying a specific product from a vendor.

## Dimensions

| column | role |
|---|---|
| transaction_id | natural key |
| purchase_order_transaction_sk | surrogate key, generated |
| transaction_date_key | date key to dim_date |
| transaction_type | standalone column for now, possibly a key to a dimension later |
| vendor_id | PurchaseOrderHeader.VendorID → dim_vendor |
| ship_method_id | PurchaseOrderHeader.ShipMethodID → dim_ship_method |
| employee_id | PurchaseOrderHeader.EmployeeID → dim_employee |
| order_date_key | PurchaseOrderHeader.OrderDate → dim_date |
| ship_date_key | PurchaseOrderHeader.ShipDate → dim_date |
| due_date_key | PurchaseOrderDetail.DueDate → dim_date |
| product_sk | Production.TransactionHistory.ProductID → dim_product |
| reference_order_id | used to join to purchase order, dropped afterwards |
| reference_order_line_id | used to join to purchase order line, dropped afterwards |

The purchase order side is two source tables, header and detail. Both are needed to get these dimensions: header for vendor, ship method, employee, order date, ship date; detail for due date.

`transaction_date_key` and `order_date_key` may hold the same values. The redundancy is kept on purpose. **look for this later.**

## Measures

| column |
|---|
| quantity |
| actual_cost |

## Dropped

- modified_date
- reference_order_id
- reference_order_line_id

## Fact table

`fact_purchase_order_transaction_history` — built: 8,788 rows (7,866 current + 922 archive).

| column | source |
|---|---|
| purchase_order_transaction_sk | generated |
| transaction_id | TransactionHistory / Archive |
| transaction_date_key | TransactionDate → dim_date |
| transaction_type | TransactionType (P) |
| vendor_id | PurchaseOrderHeader.VendorID |
| ship_method_id | PurchaseOrderHeader.ShipMethodID |
| employee_id | PurchaseOrderHeader.EmployeeID |
| product_sk | TransactionHistory.ProductID → dim_product |
| order_date_key | PurchaseOrderHeader.OrderDate → dim_date |
| ship_date_key | PurchaseOrderHeader.ShipDate → dim_date |
| due_date_key | PurchaseOrderDetail.DueDate → dim_date |
| quantity | TransactionHistory.Quantity |
| actual_cost | TransactionHistory.ActualCost |

Checks: 8,788 rows, 0 header nulls, 0 detail nulls, 0 product nulls.

The purchase order line is matched with `row_number() over (partition by PurchaseOrderID order by PurchaseOrderDetailID)`.

## Reasoning

Considered keeping only the original transaction values and drilling across through dimensions. Decided to import the dimensions from the purchase order detail into the transaction history fact, so the detail is available directly from this fact. The dimensions are taken from the source system, not from the purchase order fact table.
