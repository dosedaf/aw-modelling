# Sales order detail

## Grain

One row per customer order line: a customer buying a specific product from a salesperson.

## Dimensions from SalesOrderHeader

| # | fact column | dimension | source |
|---|---|---|---|
| 1 | CustomerID | dim_customer | Sales.Customer (+ Person.Person / Sales.Store) |
| 2 | SalesPersonID | dim_employee | Sales.SalesPerson → HumanResources.Employee |
| 3 | TerritoryID | dim_territory | Sales.SalesTerritory |
| 4 | BillToAddressID | dim_address | Person.Address |
| 5 | ShipToAddressID | dim_address | Person.Address |
| 6 | ShipMethodID | dim_ship_method | Purchasing.ShipMethod (exists) |
| 7 | CreditCardID | dim_credit_card | Sales.CreditCard |
| 8 | CurrencyRateID | dim_currency_rate | Sales.CurrencyRate |

## Dimensions from SalesOrderDetail

| # | fact column | dimension | source |
|---|---|---|---|
| 9 | ProductID | dim_product | Production.Product (exists) |
| 10 | SpecialOfferID | dim_special_offer | Sales.SpecialOffer |

## Dropped from SalesOrderDetail

- rowguid
- ModifiedDate

## Fact table

`fact_sales_order_detail`

Built: 121,317 rows.

Note: `employee_sk` points at `dim_employee.employee_sk`. There is no separate `dim_salesperson`; the 17 salespeople are rows in `dim_employee`.

### From SalesOrderDetail

| column |
|---|
| OrderQty |
| UnitPrice |
| UnitPriceDiscount |
| LineTotal |

### From SalesOrderHeader

| column | note |
|---|---|
| order_date_key | from OrderDate |
| due_date_key | from DueDate |
| ship_date_key | from ShipDate |
| Status | smallint for now, parse later |
| OnlineOrderFlag | |
| TaxAmtAllocated | allocated |
| FreightAllocated | allocated |
| TotalDue | derived: LineTotal + TaxAmtAllocated + FreightAllocated |

### Dropped from SalesOrderHeader

- rowguid
- ModifiedDate

## dim_customer

Built: 19,820 rows, `customer_sk` 1–19,820.

- Person is the individual who buys. Store is the business that buys. A dual row has both.
- Flatten these from `Person.Person` via `Sales.Customer.PersonID = Person.BusinessEntityID`:
  - FirstName
  - LastName
  - Title
  - PersonType
  - EmailPromotion
- Flatten `Sales.Store.Name` as **`store_name`**, replacing `StoreID`.
- **Note: `store_name` is not unique**: 635 names appear twice (one store-only row and one dual row per store).
  - This is not a problem: the dimension is standalone, and the fact identifies the customer by `CustomerID`, so the name is descriptive context only. Having the name is what matters.
- Territory is not in this dimension; it comes from `SalesOrderHeader` in the fact.
- Drop: TerritoryID, AccountNumber, StoreID, rowguid, ModifiedDate.

| column | source |
|---|---|
| customer_sk | generated |
| CustomerID | Sales.Customer |
| PersonID | Sales.Customer |
| FirstName | Person.Person |
| LastName | Person.Person |
| Title | Person.Person |
| PersonType | Person.Person |
| EmailPromotion | Person.Person |
| store_name | Sales.Store.Name |

## dim_territory

Built: 10 rows.

| column | source |
|---|---|
| territory_sk | generated |
| TerritoryID | Sales.SalesTerritory |
| Name | Sales.SalesTerritory |
| CountryRegionCode | Sales.SalesTerritory |
| Group | Sales.SalesTerritory |
| SalesYTD | Sales.SalesTerritory |
| SalesLastYear | Sales.SalesTerritory |

Dropped:
- **CostYTD, CostLastYear**: both are `0.0000` in all 10 rows. The source never populated them, so they carry no information. This might not be the right call if cost data lands later; documented here on purpose so the decision is visible.
- rowguid, ModifiedDate: source bookkeeping.

Note: `SalesYTD` and `SalesLastYear` are kept as they appear in the source. They are application-maintained snapshots (2019 vintage), not derived from the order facts.

## dim_address

Built: 19,614 rows.

| column | source |
|---|---|
| address_sk | generated |
| address_id | Person.Address |
| address_line1 | Person.Address |
| address_line2 | Person.Address |
| city | Person.Address |
| state_province_id | Person.StateProvince (lineage) |
| state_province_code | Person.StateProvince |
| country_region_code | Person.StateProvince |
| is_only_state_province_flag | Person.StateProvince |
| state_province_name | Person.StateProvince |
| postal_code | Person.Address |
| spatial_location | Person.Address |
| territory_id | Sales.SalesTerritory (lineage) |
| territory_name | Sales.SalesTerritory |
| territory_country_region_code | Sales.SalesTerritory |
| territory_group | Sales.SalesTerritory |
| sales_ytd | Sales.SalesTerritory |
| sales_last_year | Sales.SalesTerritory |

Two hierarchies flattened into one level: Address → StateProvince → Territory.

Dropped:
- StateProvinceID and TerritoryID: replaced by the flattened attributes.
- rowguid, ModifiedDate: dropped at all three levels.

## dim_credit_card

Built: 19,118 rows.

| column | source |
|---|---|
| credit_card_sk | generated |
| credit_card_id | Sales.CreditCard |
| card_type | Sales.CreditCard |
| card_number | Sales.CreditCard |
| exp_month | Sales.CreditCard |
| exp_year | Sales.CreditCard |

Dropped:
- ModifiedDate: source bookkeeping.

Note: `card_number` is probably an OLTP artifact and could be dropped. Kept for now.

## dim_currency_rate

Built: 13,532 rows.

| column | source |
|---|---|
| currency_rate_sk | generated |
| currency_rate_id | Sales.CurrencyRate |
| currency_rate_date | Sales.CurrencyRate |
| from_currency_code | Sales.CurrencyRate |
| to_currency_code | Sales.CurrencyRate |
| average_rate | Sales.CurrencyRate |
| end_of_day_rate | Sales.CurrencyRate |
| currency_rate_date_key | derived from CurrencyRateDate → dim_date.date_key |
| currency_name | Sales.Currency.Name, via ToCurrencyCode |
| country_region_name | Sales.CountryRegionCurrency → Person.CountryRegion, aggregated per currency code |

Dropped:
- ModifiedDate: source bookkeeping.

Note: this dimension is an outrigger to `dim_date` through `currency_rate_date_key`. Permissible; kept for now under the incremental approach.

Note: region names are aggregated with `string_agg`, because one currency can map to many regions (EUR maps to 12). A direct join would fan out the dimension.

## dim_special_offer

Built: 16 rows.

| column | source |
|---|---|
| special_offer_sk | generated |
| special_offer_id | Sales.SpecialOffer |
| description | Sales.SpecialOffer |
| discount_pct | Sales.SpecialOffer |
| type | Sales.SpecialOffer |
| category | Sales.SpecialOffer |
| start_date_key | derived from StartDate → dim_date.date_key |
| end_date_key | derived from EndDate → dim_date.date_key |
| min_qty | Sales.SpecialOffer |
| max_qty | Sales.SpecialOffer |

Dropped:
- StartDate, EndDate: replaced by the two date keys.
- rowguid, ModifiedDate: source bookkeeping.

Note: this dimension is an outrigger to `dim_date` through `start_date_key` and `end_date_key`. Permissible; kept for now under the incremental approach.

## dim_product

Built: 504 rows.

| column | source |
|---|---|
| product_sk | generated |
| product_id | Production.Product |
| name | Production.Product |
| make_flag | Production.Product |
| finished_goods_flag | Production.Product |
| color | Production.Product |
| safety_stock_level | Production.Product |
| reorder_point | Production.Product |
| standard_cost | Production.Product |
| list_price | Production.Product |
| size | Production.Product |
| size_unit_measure_code | Production.Product |
| weight_unit_measure_code | Production.Product |
| weight | Production.Product |
| days_to_manufacture | Production.Product |
| product_line | Production.Product |
| class | Production.Product |
| style | Production.Product |
| subcategory_name | Production.ProductSubcategory |
| category_name | Production.ProductCategory |
| model_name | Production.ProductModel |
| sell_start_date_key | derived from SellStartDate → dim_date.date_key |
| sell_end_date_key | derived from SellEndDate → dim_date.date_key |
| discontinued_date_key | derived from DiscontinuedDate → dim_date.date_key |

Notes:
- Dates are snowflaked to `dim_date` through the three keys. NULL source dates stay NULL.
- Subcategory and category are flattened to names, and model to a name. Not going deeper (no illustrations, no catalog description).
- No IDs left except `product_sk` and `product_id`.
- Unit measure codes: Kimball mentioned something about measurements, local vs global UOM. Revisit.
- Dropped rowguid, ModifiedDate.

## Reasoning and decisions

### Party key naming (open)

`BusinessEntityID` is one value domain but carries different names across the source: `PersonID` and `StoreID` in `Sales.Customer`, `EmployeeID` in `Purchasing.PurchaseOrderHeader`, `SalesPersonID` in `SalesOrderHeader`, `VendorID`, and plain `BusinessEntityID` elsewhere. Not resolved; documented so it is never guessed silently.

### dim_customer

`Sales.Customer` answers "who buys": a person, a store, or both.

| kind | customers | orders |
|---|---|---|
| person only | 18,484 | 27,659 (online) |
| store only | 701 | 0 |
| both | 635 | 3,806 (reseller) |

Every dual-row store also has a store-only row, so 635 stores occupy 1,270 customer rows. The store-only rows never receive an order.

Decision: no separate person dimension. Person attributes and the store name are flattened into the customer row. `store_name` is not unique (635 names appear twice), but that is accepted: the fact identifies the customer by `CustomerID`, and the name is descriptive context. Territory was left out of this dimension because it is already carried by `SalesOrderHeader` in the fact.

### dim_territory

10 rows. `CostYTD` and `CostLastYear` were dropped because both are `0.0000` in all 10 rows. The source never populated them. This may be the wrong call if cost data ever lands; the decision is recorded so it stays visible. `SalesYTD` and `SalesLastYear` were kept as source snapshots (2019 vintage), not as derived facts.

### dim_address

Address → StateProvince → Territory is a fixed-depth hierarchy, not ragged. If the territory key is missing, territory attributes are null; if the state province key is missing, both blocks are null. That was accepted.

The two hierarchies are flattened into one level instead of snowflaked. Attributes keep their source order: the state province block follows `StateProvince` order, the territory block follows `SalesTerritory` order. The territory block sits after `postal_code` and `spatial_location`.

### dim_credit_card

Kept everything except `ModifiedDate`. `card_number` is probably an OLTP artifact and could be dropped later.

### dim_currency_rate

Outrigger to `dim_date` via `currency_rate_date_key`. Permissible; kept for now under the incremental approach.

### dim_special_offer

Outrigger to `dim_date` via `start_date_key` and `end_date_key`. Permissible; kept for now under the incremental approach.

### dim_product

Subcategory, category and model are flattened to names. Not going deeper: no illustrations, no catalog description. The three product dates are outriggers to `dim_date`. No IDs remain except `product_sk` and `product_id`. Unit measure codes carry an open question about local vs global UOM.

### fact_sales_order_detail

Grain is one order line: 121,317 rows. `employee_sk` points at `dim_employee` because there is no separate `dim_salesperson`; the 17 salespeople are employees.

`TaxAmt` and `Freight` are allocated by each line's share of `LineTotal`. The allocation is basic math with per-line rounding, so the totals drift slightly from the header:

| measure | drift |
|---|---|
| tax_amt_allocated | −0.0003 |
| freight_allocated | +1.63 |
| total_due | +1.65 |

That drift is accepted for now. `status` is kept as a smallint and is meant to be parsed later.

OLTP artifacts dropped from the fact: `SalesOrderNumber`, `PurchaseOrderNumber`, `AccountNumber`, `CarrierTrackingNumber`, `CreditCardApprovalCode`, `Comment`, `SubTotal` (kept `LineTotal`), `rowguid`, `ModifiedDate`.

### Conventions

- Surrogate keys on every dimension and fact, incrementing integers.
- snake_case for all OLAP table and column names.
- `dim_date` covers 2005-01-01 to 2026-12-31 (8,035 rows).
- `dim_employee` and `dim_ship_method` are reused from the purchasing process.
