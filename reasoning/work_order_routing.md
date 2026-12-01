# work_order_routing

## Grain

One row represents a routing of each operation sequence on a specific work order.

Note: do I need to include ProductID in the grain? Confused about what defines a grain: does it come from the dimensions, or from the key? If it comes from the key, the grain is right, because the routing already carries the context.

## Dimensions

| column | role |
|---|---|
| work_order_id | natural key |
| product_sk | WorkOrderRouting.ProductID → dim_product |
| scheduled_start_date_key | ScheduledStartDate → dim_date |
| scheduled_end_date_key | ScheduledEndDate → dim_date |
| actual_start_date_key | ActualStartDate → dim_date |
| actual_end_date_key | ActualEndDate → dim_date |
| operation_sequence | standalone column for now |
| location_sk | LocationID → dim_location (not built yet) |

Note: I probably need a key that revolves around the operations, not only `work_order_id`. For now `work_order_id` is the natural key.

## Measures

| column |
|---|
| actual_resource_hrs |
| planned_cost |
| actual_cost |

## Dropped

- modified_date

## dim_location

Built: 14 rows.

| column | source |
|---|---|
| location_sk | generated |
| location_id | Production.Location |
| name | Production.Location |
| cost_rate | Production.Location |
| availability | Production.Location |

## Fact table

`fact_work_order_routing` — built: 67,131 rows.

| column | source |
|---|---|
| work_order_routing_sk | generated |
| work_order_id | WorkOrderRouting.WorkOrderID |
| product_sk | WorkOrderRouting.ProductID → dim_product |
| scheduled_start_date_key | ScheduledStartDate → dim_date |
| scheduled_end_date_key | ScheduledEndDate → dim_date |
| actual_start_date_key | ActualStartDate → dim_date |
| actual_end_date_key | ActualEndDate → dim_date |
| operation_sequence | WorkOrderRouting.OperationSequence |
| location_sk | WorkOrderRouting.LocationID → dim_location |
| actual_resource_hrs | WorkOrderRouting.ActualResourceHrs |
| planned_cost | WorkOrderRouting.PlannedCost |
| actual_cost | WorkOrderRouting.ActualCost |

Checks: 67,131 rows, 67,131 distinct keys, 0 product nulls, 0 location nulls, 0 date nulls.
