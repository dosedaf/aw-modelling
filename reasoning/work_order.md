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
