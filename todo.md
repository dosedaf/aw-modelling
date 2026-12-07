# AW OLAP: to-do

## Business processes

Current:
- (nothing right now)

On hold (started, paused):
- (nothing right now)

Later (not started):

Doubt:
- Sales.ShoppingCartItem

Done:
- [x] Purchasing.PurchaseOrderDetail + PurchaseOrderHeader
- [x] Sales.SalesOrderDetail + SalesOrderHeader
- [x] Purchasing transaction history fact (8,788 rows)
- [x] Sales transaction history fact (121,317 rows)
- [x] Production.WorkOrderRouting (67,131 rows)
- [x] Work order transaction history fact (72,591 rows)
- [x] dim_shift (3 rows)
- [x] dim_department (16 rows)
- [x] fact_employee_department_history (296 rows, factless)
- [x] fact_employee_pay_history (316 rows)
- [x] fact_sales_person_quota_history (163 rows)
- [x] fact_sales_territory_history (17 rows, factless)
- [x] fact_job_candidate (13 rows, factless)
- [x] fact_product_vendor (460 rows)
- [x] dim_sales_reason (10 rows)
- [x] fact_sales_order_reason (27,647 rows, factless)
- [x] fact_product_special_offer (538 rows, factless)
- [x] fact_product_cost_history (395 rows)
- [x] dim_state_province (181 rows)
- [x] fact_sales_tax_rate (29 rows)
- [x] dim_unit_measure (38 rows)
- [x] fact_bill_of_materials (2,679 rows)
- [x] fact_product_inventory (1,069 rows)
- [x] fact_product_list_price_history (395 rows)
- [x] dim_employee extended with salesperson attributes, facts renamed to employee_sk

## Work order process (on hold)

Done:
- [x] grain: one row per work order on a specific product
- [x] reasoning doc created (`reasoning/work_order.md`)
- [x] dim_scrap_reason (16 rows): look for this later
- [x] fact_work_order (72,591 rows)

## Sales order process (completed)

Done:
- [x] grain: one row per SalesOrderDetail line (a customer buying a specific product from a salesperson)
- [x] dim_customer (19,820 rows, customer_sk 1–19,820)
- [x] dim_territory (10 rows, CostYTD/CostLastYear dropped, all zero)
- [x] dim_address (19,614 rows, state province + territory flattened)
- [x] dim_credit_card (19,118 rows)
- [x] dim_currency_rate (13,532 rows, snowflaked to dim_date)
- [x] dim_special_offer (16 rows, snowflaked to dim_date)
- [x] dim_product rebuilt (subcategory/category/model names flattened, dates snowflaked)
- [x] fact_sales_order_detail (121,317 rows)
- [x] snake_case for all table and column names (OLAP only)

## Purchasing process (completed)

Done:
- [x] grain: one row per PurchaseOrderDetail line
- [x] dim_vendor
- [x] dim_ship_method
- [x] dim_employee (290 rows, employee fields minus NationalIDNumber/LoginID/rowguid + person name, title, EmailPromotion, PersonType)
- [x] dim_product (504 rows, product_sk 1–504)
- [x] dim_date (2005-01-01 → 2026-12-31, 8,035 rows)
- [x] fact_purchase_order_detail (header context + header amounts allocated, order_detail_sk)
- [x] surrogate keys on every dim and fact (incrementing ints)
- [x] money as DECIMAL(19,4), not DOUBLE
- [x] trim junk columns from dims (rowguid, ModifiedDate, PurchasingWebServiceURL)
- [x] Status as text: Pending / Approved / Rejected / Complete
- [x] fact date keys: order_date_key, ship_date_key, due_date_key → dim_date; raw dates + ModifiedDate dropped

Next:
- [ ] allocation residual so per-PO sums close

## Look for later

- Work order routing natural key: is `work_order_id` enough, or does the key need to revolve around the operations? `work_order_id` for now.
- Work order routing grain: does `ProductID` belong in the grain? The grain may come from the key, not the dimensions.
- dim_scrap_reason exists as its own dimension even though it is just a name. Kept for now.
- `fact_purchase_order_transaction_history`: `transaction_date_key` and `order_date_key` may hold the same values. Redundancy kept on purpose.
- Transaction history subtype facts drop `reference_order_id` and `reference_order_line_id` after the join, so the by-order link is closed. Not resolved.
- `fact_work_order_transaction_history` does not import `ScrapReasonID` from the work order. May matter for drill across. look for this later.
- Outrigger dimensions (`dim_currency_rate`, `dim_special_offer`, `dim_product`) point at `dim_date`. Not sure it is the right call, this is just the reasoning for now.
- `ProductVendor`: standard_price, min/max/on-order quantities and lead time may be descriptive context rather than measures, depending on whether we aggregate. look for this later.
- `dim_employee` extended with salesperson attributes: no Kimball theory found for this, not really flattening a normalized dimension. look for this later.
- `dim_employee` uses `is_salesperson` plus nulls for non-salespeople instead of an "N/A" value. look for this later.
- `fact_bill_of_materials`: `product_assembly_sk` and `component_sk` both point at `dim_product` in two roles. Whether they should be named `_id` or `_sk` is unresolved. look for this later.
- `fact_sales_order_reason` is bridge-shaped but has no group key. To act as a real bridge it needs `reason_group_sk`, and the sales fact must carry that key; joining would then fan out and need a weighting factor. look for this later.

## For V2

- Party hub or party dimension. Not for v1. The role dimensions already answer the role-level questions, and `business_entity_id` handles dedupe.
- Person.AddressType, BusinessEntity, BusinessEntityAddress, BusinessEntityContact, ContactType. Deferred with the hub; they are the party layer, not needed for v1 stars.

## Issues

- [ ] Shared party key under different names: `Person.BusinessEntityID`, `Sales.Customer.PersonID`, `Sales.Customer.StoreID`, `HumanResources.Employee.BusinessEntityID`, `Sales.SalesPerson.BusinessEntityID`, `Purchasing.Vendor.BusinessEntityID`, `Sales.Store.BusinessEntityID`. Same value domain, different column names. Decide a consistent rule.
- [ ] SalesPerson: what the fuck is a salesperson, and what are SalesQuota, SalesYTD and SalesLastYear doing there? Are they measurements, or just descriptive context for what the salesperson has done? No idea yet. Feels unsafe, come back to it.
- [ ] size_unit_measure_code / weight_unit_measure_code: Kimball said something about measurement units, local vs global. Revisit.
- [ ] fact_sales_order_detail allocation drift: freight +1.63, tax −0.0003, total_due +1.65 vs header. Basic math only, slight drift accepted for now.
- [ ] `fact_product_vendor.unit_measure_code` points at no dimension. `dim_unit_measure` does not exist yet, and the fact uses the natural key instead of an SK.

## Resolved issues

- [x] `fact_purchase_order_detail.product_sk` now resolved from `dim_product`; 0 nulls, 0 orphans.

- [x] `fact_sales_order_reason`: `sales_order_id` stays a degenerate key; the header context is imported from `SalesOrderHeader` at ETL time, so no fact to fact join.

- [x] `fact_sales_order_transaction_history` grain: stated as a transaction history record of a customer buying a specific product from a salesperson.

- [x] `Sales.SpecialOffer` is a dimension, not a fact. `discount_pct`, `min_qty`, `max_qty` are descriptive context, not measures.

- [x] Dimension key naming: surrogate keys use `_sk`, natural keys keep `_id`, date keys use `_key`. Documented convention, no rename.
- [x] `fact_purchase_order_transaction_history.transaction_type` dropped, matching the sales subtype fact.
- [x] dim_address flattening. Fixed-depth hierarchy: address → state province → territory. Missing territory key → territory null; missing state province → both null. Not ragged, so nulls are fine. Flattened attributes keep the source table order: state province block in StateProvince order, territory block in SalesTerritory order.
- [x] dim_currency_rate → dim_date is an outrigger dimension. Permissible, not harmful; probably can be fixed later. Keeping it for now because we're doing the incremental approach.
- [x] dim_special_offer → dim_date (start_date_key, end_date_key) is an outrigger dimension. Same: permissible, not harmful, fix later, keeping it for now.
- [x] Transaction history fact shape: split into three subtype facts, one per type. Purchase and sales are built, work order is on hold.
- [x] Transaction history dimensions: import every dimension available at the transaction row's grain, not only customer and salesperson. Importing means resolving natural keys from the source order header/detail against the existing OLAP dimensions at ETL time, not reading them from the order fact. Dropping a dimension does not change the grain; it removes a question and closes a drill-across path. The only exclusion is a dimension finer than the transaction row. `Quantity` is the ledger value and must never be summed with the order fact's quantity in the same query. `ActualCost` stays as transaction history's own measure where the order fact lacks it. No supertype, no conformed order dimension. See `reasoning/struggles.md` 2026-12-01 and `reasoning/session_2026-12-01_transaction_history_drill_across.md`.

