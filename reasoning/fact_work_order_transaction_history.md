# fact_work_order_transaction_history

> On hold: I think I have to redo the fact work order because for something I don't know I have to make sense of everything because the fucking routing shit is fucking up the transaction history.

> ReferenceOrderLineID only has the value 0. That is the only value there is, so this can focus on the header level instead of each OperationSequence. The work order transaction history can just join `ReferenceOrderID` to `WorkOrderID` in the source system.

> One transaction history points to a work order in the work order table, not in the work order routing table. So this is the right way to have a subtype for work order that is related to transaction history. This is just my opinion, but this is my reasoning.

## Grain

One row represents a transaction history record for a work order to make a specific product.

## Dimensions

| column | role |
|---|---|
| transaction_id | natural key |
| work_order_transaction_sk | surrogate key, generated |
| transaction_date_key | date key to dim_date |
| product_sk | key to dim_product |
| transaction_type | attribute, standalone column in the fact |
| start_date_key | WorkOrder.StartDate → dim_date |
| end_date_key | WorkOrder.EndDate → dim_date |
| due_date_key | WorkOrder.DueDate → dim_date |

Dimensions from the work order source: start date, end date, due date are imported. Joined with `ReferenceOrderID = WorkOrderID`.

Note: end date and due date are both imported because they come from the same order key, so they are related. They are not always identical: 19,835 of 72,591 work orders have `EndDate = DueDate`.

Note: `ScrapReasonID` is not imported from the work order table. Transaction history has nothing about scrap reason, so it is not relevant here. It might matter for drill across, so **look for this later.**

## Measures

| column |
|---|
| quantity |
| actual_cost |

## Dropped

- modified_date
- transaction_type: to be dropped, same as the sales subtype fact.
- reference_order_id: used to join to `WorkOrderID` in the source, dropped afterwards.
- reference_order_line_id: always 0, no information, dropped.

## Fact table

`fact_work_order_transaction_history` — built: 72,591 rows.

| column | source |
|---|---|
| work_order_transaction_sk | generated |
| transaction_id | TransactionHistory / TransactionHistoryArchive |
| product_sk | TransactionHistory.ProductID → dim_product |
| transaction_date_key | TransactionDate → dim_date |
| start_date_key | WorkOrder.StartDate → dim_date |
| end_date_key | WorkOrder.EndDate → dim_date |
| due_date_key | WorkOrder.DueDate → dim_date |
| quantity | TransactionHistory.Quantity |
| actual_cost | TransactionHistory.ActualCost |

Joined with `ReferenceOrderID = WorkOrderID`.

Checks: 72,591 rows, 72,591 distinct keys, 0 product nulls, 0 work order nulls.
