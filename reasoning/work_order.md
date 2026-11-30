# Work order

## Grain

One row represents a work order on a specific product.

## Dimensions

| fact column | dimension | source |
|---|---|---|
| product_id | dim_product | Production.Product (exists) |
| start_date_key | dim_date | derived from StartDate → dim_date.date_key |
| end_date_key | dim_date | derived from EndDate → dim_date.date_key |
| due_date_key | dim_date | derived from DueDate → dim_date.date_key |
| scrap_reason_id | dim_scrap_reason | Production.ScrapReason (built) |

## Measures

| column | source |
|---|---|
| order_qty | Production.WorkOrder |
| stocked_qty | Production.WorkOrder |
| scrapped_qty | Production.WorkOrder |

## Keys

| key | column |
|---|---|
| natural key | work_order_id |
| surrogate key | work_order_sk (generated) |

## Dropped

- modified_date

## dim_scrap_reason

Built: 16 rows.

| column | source |
|---|---|
| scrap_reason_sk | generated |
| scrap_reason_id | Production.ScrapReason |
| name | Production.ScrapReason |

Note: scrap reason is literally just a name, and only 729 of 72,591 work orders carry one. Chained it into its own dimension anyway — it is not a snowflake, it is standalone and it is reused. **look for this later.**

## Fact table

`fact_work_order` — built: 72,591 rows.

| column | source |
|---|---|
| work_order_sk | generated |
| work_order_id | Production.WorkOrder |
| product_sk | dim_product |
| start_date_key | StartDate → dim_date |
| end_date_key | EndDate → dim_date |
| due_date_key | DueDate → dim_date |
| scrap_reason_sk | dim_scrap_reason (NULL when no scrap) |
| order_qty | Production.WorkOrder |
| stocked_qty | Production.WorkOrder |
| scrapped_qty | Production.WorkOrder |

Dropped:
- modified_date

Checks: 72,591 rows, 72,591 distinct `work_order_sk`, 0 product nulls, 0 date orphans, 71,862 null `scrap_reason_sk`.
