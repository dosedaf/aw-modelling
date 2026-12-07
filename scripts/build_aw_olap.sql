-- Build db/aw-olap.duckdb from db/oltp.duckdb.
--
--   make olap
--
-- This file is only the manifest. The DDL lives in scripts/olap/, one file per
-- table, grouped by business process. This script attaches the source, reads
-- the files in dependency order, then detaches.
--
-- Run from the repo root: nested .read paths resolve against the current
-- directory, not against this file.
--
-- Run with the DuckDB UI stopped: the UI holds a write lock on the target.
-- The script is idempotent; CREATE OR REPLACE rebuilds the tables in place.
-- Source is attached read-only, so the OLTP database is never modified.
-- All table and column names in the OLAP layer are snake_case.

ATTACH 'db/oltp.duckdb' AS oltp (READ_ONLY);

-- Conformed dimensions (read before any fact).
.read scripts/olap/dimensions/dim_date.sql
.read scripts/olap/dimensions/dim_product.sql
.read scripts/olap/dimensions/dim_customer.sql
.read scripts/olap/dimensions/dim_territory.sql
.read scripts/olap/dimensions/dim_address.sql
.read scripts/olap/dimensions/dim_credit_card.sql
.read scripts/olap/dimensions/dim_currency_rate.sql
.read scripts/olap/dimensions/dim_special_offer.sql
.read scripts/olap/dimensions/dim_employee.sql
.read scripts/olap/dimensions/dim_vendor.sql
.read scripts/olap/dimensions/dim_ship_method.sql
.read scripts/olap/dimensions/dim_scrap_reason.sql
.read scripts/olap/dimensions/dim_location.sql
.read scripts/olap/dimensions/dim_shift.sql
.read scripts/olap/dimensions/dim_department.sql
.read scripts/olap/dimensions/dim_sales_reason.sql
.read scripts/olap/dimensions/dim_state_province.sql
.read scripts/olap/dimensions/dim_unit_measure.sql

-- Sales.
.read scripts/olap/sales/01_fact_sales_order_detail.sql
.read scripts/olap/sales/02_fact_sales_order_transaction_history.sql
.read scripts/olap/sales/03_fact_sales_person_quota_history.sql
.read scripts/olap/sales/04_fact_sales_territory_history.sql
.read scripts/olap/sales/05_fact_sales_order_reason.sql
.read scripts/olap/sales/06_fact_product_special_offer.sql
.read scripts/olap/sales/07_fact_sales_tax_rate.sql

-- Purchasing.
.read scripts/olap/purchasing/01_fact_purchase_order_detail.sql
.read scripts/olap/purchasing/02_fact_purchase_order_transaction_history.sql
.read scripts/olap/purchasing/03_fact_product_vendor.sql

-- Production.
.read scripts/olap/production/01_fact_work_order.sql
.read scripts/olap/production/02_fact_work_order_routing.sql
.read scripts/olap/production/03_fact_work_order_transaction_history.sql
.read scripts/olap/production/04_fact_product_cost_history.sql
.read scripts/olap/production/05_fact_bill_of_materials.sql
.read scripts/olap/production/06_fact_product_inventory.sql
.read scripts/olap/production/07_fact_product_list_price_history.sql

.read scripts/olap/human_resources/01_fact_employee_department_history.sql
.read scripts/olap/human_resources/02_fact_employee_pay_history.sql
.read scripts/olap/human_resources/03_fact_job_candidate.sql

DETACH oltp;
