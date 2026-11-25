# Exploring the OLTP source

Queries that answer "what is actually in here", with the value each one returns
on the current build. Numbers are from the 2025 refresh of the sample, so orders
run 2022-05-30 to 2025-06-29.

Run any of these with `./q "<query>"`, or paste them into the UI from `make ui`.

## Shape of the database

```sql
select schema_name, count(*) as tables, sum(rows) as rows
from _meta.tables group by 1 order by 2 desc;
```

```
Production      25   349,894
Sales           19   253,735
Person          13   141,250
HumanResources   6       934
Purchasing       5    13,426
```

Biggest tables, useful for knowing where the volume is:

```sql
select schema_name || '.' || table_name as tbl, rows
from _meta.tables order by rows desc limit 10;
```

```
Sales.SalesOrderDetail                121,317
Production.TransactionHistory         113,443
Production.TransactionHistoryArchive   89,253
Production.WorkOrder                   72,591
Production.WorkOrderRouting            67,131
Sales.SalesOrderHeader                 31,465
Sales.SalesOrderHeaderSalesReason      27,647
Person.BusinessEntity                  20,777
Person.Person                          19,972
Person.Address                         19,614
```

## Relationships without opening the DDL

```sql
select table_name, columns, ref_schema || '.' || ref_table as references, ref_columns
from _meta.foreign_keys where ref_table = 'Customer' order by 1;
```

```
SalesOrderHeader   [CustomerID]   Sales.Customer   [CustomerID]
```

Reverse direction, what a table points at:

```sql
select table_name, columns, ref_schema || '.' || ref_table as references
from _meta.foreign_keys
where schema_name = 'Sales' and table_name = 'SalesOrderHeader';
```

## Sales

Monthly volume. June 2025 is a partial month, the data stops on the 29th.

```sql
select substr(cast(OrderDate as varchar), 1, 7) as month,
       count(*) as orders, round(sum(TotalDue)) as revenue
from Sales.SalesOrderHeader group by 1 order by 1;
```

By territory:

```sql
select t.Name as territory, count(*) as orders, round(sum(h.TotalDue)) as revenue
from Sales.SalesOrderHeader h join Sales.SalesTerritory t using (TerritoryID)
group by 1 order by 3 desc;
```

```
Southwest   6,224   27,150,595
Canada      4,067   18,398,929
Northwest   4,594   18,061,660
Australia   6,843   11,814,376
Central       385    8,913,299
```

Top products by line revenue:

```sql
select p.Name, sum(d.LineTotal)::decimal(19,2) as revenue, sum(d.OrderQty) as units
from Sales.SalesOrderDetail d join Production.Product p using (ProductID)
group by 1 order by 2 desc limit 10;
```

Category roll-up, which is a three table join because of the subcategory level:

```sql
select c.Name as category, sc.Name as subcategory, count(*) as products
from Production.Product p
join Production.ProductSubcategory sc using (ProductSubcategoryID)
join Production.ProductCategory c using (ProductCategoryID)
group by all order by 3 desc limit 5;
```

## Who is buying

`Customer` holds both people and stores, with exactly one of the two keys set:

```sql
select case when PersonID is not null then 'person'
            when StoreID  is not null then 'store' end as kind,
       count(*) as customers
from Sales.Customer group by 1;
```

```
person  19,119
store      701
```

Online versus reseller, and order status:

```sql
select OnlineOrderFlag, Status, count(*) as orders
from Sales.SalesOrderHeader group by all order by 3 desc;
```

```
true    5   27,659
false   5    3,806
```

Every row has status 5 and a ShipDate, so this snapshot contains shipped orders
only. There is no "open order" state to model against.

## Order lifecycle timings

```sql
select count(*) filter (where ShipDate is null) as unshipped,
       count(*) as total,
       round(avg(datediff('day', OrderDate, ShipDate)), 1) as avg_days_to_ship,
       round(avg(datediff('day', OrderDate, DueDate)), 1) as avg_days_to_due
from Sales.SalesOrderHeader;
```

```
0   31,465   7.0   12.0
```

## Why orders happen

```sql
select r.Name as reason, count(*) as orders
from Sales.SalesOrderHeaderSalesReason sr join Sales.SalesReason r using (SalesReasonID)
group by 1 order by 2 desc;
```

```
Price           17,473
On Promotion     3,515
Manufacturer     1,746
Quality          1,551
Other            1,395
```

One order can carry several reasons, so the counts add up past 31,465.

## Inventory is a snapshot with no history

```sql
select count(*) as rows, count(distinct ProductID) as products,
       count(distinct LocationID) as locations, sum(Quantity) as units
from Production.ProductInventory;
```

```
1,069   432   14   335,974
```

There is no date column here. Any time series of stock levels has to be built by
sampling this table on a schedule, it cannot be replayed from the source.

## History tables that already look temporal

```sql
select count(*) as rows, count(distinct ProductID) as products,
       min(StartDate)::date as first_change, max(StartDate)::date as last_change
from Production.ProductListPriceHistory;
```

```
395   293   2022-05-30   2024-05-29
```

`ProductCostHistory`, `ProductListPriceHistory`, `EmployeeDepartmentHistory` and
`EmployeePayHistory` all carry start and end dates. `Product` additionally has
`SellStartDate` / `SellEndDate`.

## Employee hierarchy

```sql
select OrganizationLevel, count(*) as employees
from HumanResources.Employee group by 1 order by 1;
```

```
1       6
2      27
3      66
4     190
NULL    1
```

The single NULL is the CEO: `OrganizationNode` is empty in the dump for that row,
which is why the level is unknown. Everything else is a clean four level tree in
a `hierarchyid` path like `/1/1/`.

## Addresses are many to many

```sql
select count(distinct BusinessEntityID) as entities, count(*) as links
from Person.BusinessEntityAddress;
```

```
19,579   19,614
```

A few entities have more than one address, and the link table carries
`AddressType` (Archive, Billing, Home, Main Office, Primary, Shipping).

## Looking at what the source really said

The typed tables are convenient but converted. When a value looks wrong, check
the raw copy, which is the untouched text:

```sql
select * from raw.person_person where BusinessEntityID = 1;
```

Known quirks in this dataset worth remembering:

- Orders only exist in the shipped state; `Status` is 5 everywhere.
- The `2025-06` month is truncated on the 29th, so never compare it to a full month.
- `ProductInventory` has no time dimension.
- Employee 1 has no organisation node in the dump, so its level is unknown.
- The manager relationship is encoded only in the `OrganizationNode` path, there
  is no `ManagerID` column.
- The dump was regenerated in 2025, so `ModifiedDate` values are 2025 even
  though the business dates are 2022 to 2025.
