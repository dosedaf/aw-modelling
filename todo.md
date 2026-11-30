# AW OLAP — to-do

## Currently working on

- Production.WorkOrder — grain declared, dimensions and fact next (`reasoning/work_order.md`)

## On hold

- Production.TransactionHistory + TransactionHistoryArchive — stopped on the open questions: which fact shape, and whether to integrate through conformed dimensions instead of fact → fact. See `reasoning/transaction_history_and_archive.md`.

## Work order process

Done:
- [x] grain: one row per work order on a specific product
- [x] reasoning doc created (`reasoning/work_order.md`)
- [x] dim_scrap_reason (16 rows) — look for this later

Next:
- [ ] fact_work_order: work_order_sk, work_order_id, product_sk, start/end/due date keys, scrap_reason_sk, order_qty, stocked_qty, scrapped_qty

## Sales order process (completed)

Done:
- [x] grain: one row per SalesOrderDetail line (a customer buying a specific product from a salesperson)
- [x] dim_customer (19,820 rows, customer_sk 1–19,820)
- [x] dim_territory (10 rows, CostYTD/CostLastYear dropped — all zero)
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

## Issues

- [ ] Shared party key under different names: `Person.BusinessEntityID`, `Sales.Customer.PersonID`, `Sales.Customer.StoreID`, `HumanResources.Employee.BusinessEntityID`, `Sales.SalesPerson.BusinessEntityID`, `Purchasing.Vendor.BusinessEntityID`, `Sales.Store.BusinessEntityID`. Same value domain, different column names — decide a consistent rule.
- [ ] SalesPerson: what the fuck is a salesperson, and what are SalesQuota, SalesYTD and SalesLastYear doing there? Are they measurements, or just descriptive context for what the salesperson has done? No idea yet. Feels unsafe, come back to it.
- [ ] size_unit_measure_code / weight_unit_measure_code: Kimball said something about measurement units, local vs global. Revisit.
- [ ] fact_sales_order_detail allocation drift: freight +1.63, tax −0.0003, total_due +1.65 vs header. Basic math only, slight drift accepted for now.
- [ ] Transaction history fact shape and integration — on hold, see `reasoning/transaction_history_and_archive.md`.

## Resolved issues

- [x] dim_address flattening — fixed-depth hierarchy: address → state province → territory. Missing territory key → territory null; missing state province → both null. Not ragged, so nulls are fine. Flattened attributes keep the source table order: state province block in StateProvince order, territory block in SalesTerritory order.
- [x] dim_currency_rate → dim_date is an outrigger dimension. Permissible, not harmful; probably can be fixed later. Keeping it for now because we're doing the incremental approach.
- [x] dim_special_offer → dim_date (start_date_key, end_date_key) is an outrigger dimension. Same: permissible, not harmful, fix later, keeping it for now.

## Processes (in order, as observed)

1. [ ] HumanResources.EmployeeDepartmentHistory
2. [ ] HumanResources.EmployeePayHistory
3. [ ] HumanResources.JobCandidate
4. [ ] Production.TransactionHistory — on hold
5. [ ] Production.TransactionHistoryArchive — on hold
6. [ ] Production.WorkOrder — working
7. [ ] Production.WorkOrderRouting
8. [x] Purchasing.PurchaseOrderDetail + PurchaseOrderHeader
9. [x] Sales.SalesOrderDetail + SalesOrderHeader
10. [ ] Sales.SalesPersonQuotaHistory
11. [ ] Sales.SalesTaxRate
12. [ ] Sales.SalesTerritoryHistory
13. [ ] Sales.ShoppingCartItem
14. [ ] Sales.SpecialOffer
