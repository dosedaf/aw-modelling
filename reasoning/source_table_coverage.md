# Source table coverage

How much of each source schema is used by the OLAP build.

43 of 68 used. Counting the 6 tables marked not needed in analytics as handled: 49 of 68, 72%.

## Not done

### HumanResources (0 of 6 not done)

- none

### Person (9 of 13 not done)

- [ ] AddressType (6)
- [ ] BusinessEntity (20,777)
- [ ] BusinessEntityAddress (19,614)
- [ ] BusinessEntityContact (909)
- [ ] ContactType (20)
- [ ] ~~EmailAddress (19,972)~~ (not needed in analytics)
- [ ] ~~Password (19,972)~~ (not needed in analytics)
- [ ] ~~PersonPhone (19,972)~~ (not needed in analytics)
- [ ] ~~PhoneNumberType (3)~~ (not needed in analytics)

### Production (14 of 25 not done)

- [ ] BillOfMaterials (2,679)
- [ ] Culture (8)
- [ ] Document (12)
- [ ] Illustration (5)
- [ ] ProductDescription (762)
- [ ] ProductDocument (32)
- [ ] ProductInventory (1,069)
- [ ] ProductListPriceHistory (395)
- [ ] ProductModelIllustration (7)
- [ ] ProductModelProductDescriptionCulture (762)
- [ ] ProductPhoto (101)
- [ ] ProductProductPhoto (504)
- [ ] ProductReview (4)
- [ ] UnitMeasure (38)

### Purchasing (0 of 5 not done)

- none

### Sales (2 of 19 not done)

- [ ] ~~PersonCreditCard (19,118)~~ (not needed in analytics)
- [ ] ~~ShoppingCartItem (3)~~ (not needed in analytics)

## Done

### HumanResources (6 of 6 done)

- [x] Department (16)
- [x] Employee (290)
- [x] EmployeeDepartmentHistory (296)
- [x] EmployeePayHistory (316)
- [x] JobCandidate (13)
- [x] Shift (3)

### Person (4 of 13 done)

- [x] Address (19,614)
- [x] CountryRegion (238)
- [x] Person (19,972)
- [x] StateProvince (181)

### Production (11 of 25 done)

- [x] Location (14)
- [x] Product (504)
- [x] ProductCategory (4)
- [x] ProductCostHistory (395)
- [x] ProductModel (128)
- [x] ProductSubcategory (37)
- [x] ScrapReason (16)
- [x] TransactionHistory (113,443)
- [x] TransactionHistoryArchive (89,253)
- [x] WorkOrder (72,591)
- [x] WorkOrderRouting (67,131)

### Purchasing (5 of 5 done)

- [x] ProductVendor (460)
- [x] PurchaseOrderDetail (8,845)
- [x] PurchaseOrderHeader (4,012)
- [x] ShipMethod (5)
- [x] Vendor (104)

### Sales (17 of 19 done)

- [x] CountryRegionCurrency (109)
- [x] CreditCard (19,118)
- [x] Currency (105)
- [x] CurrencyRate (13,532)
- [x] Customer (19,820)
- [x] SalesOrderDetail (121,317)
- [x] SalesOrderHeader (31,465)
- [x] SalesOrderHeaderSalesReason (27,647)
- [x] SalesPerson (17)
- [x] SalesPersonQuotaHistory (163)
- [x] SalesReason (10)
- [x] SalesTaxRate (29)
- [x] SalesTerritory (10)
- [x] SalesTerritoryHistory (17)
- [x] SpecialOffer (16)
- [x] SpecialOfferProduct (538)
- [x] Store (701)
