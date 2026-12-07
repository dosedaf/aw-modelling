# Source table coverage v1

How much of each source schema is used by the OLAP build.

47 of 47 used, 100%. Tables marked not needed in analytics or deferred to V2 are excluded from the total.

## Not done

### HumanResources (0 not done of 6)

- none

### Person (0 not done of 4)

- [ ] ~~AddressType (6)~~ (V2)
- [ ] ~~BusinessEntity (20,777)~~ (V2)
- [ ] ~~BusinessEntityAddress (19,614)~~ (V2)
- [ ] ~~BusinessEntityContact (909)~~ (V2)
- [ ] ~~ContactType (20)~~ (V2)
- [ ] ~~EmailAddress (19,972)~~ (not needed in analytics)
- [ ] ~~Password (19,972)~~ (not needed in analytics)
- [ ] ~~PersonPhone (19,972)~~ (not needed in analytics)
- [ ] ~~PhoneNumberType (3)~~ (not needed in analytics)

### Production (0 not done of 15)

- [ ] ~~Culture (8)~~ (not needed in analytics)
- [ ] ~~Document (12)~~ (not needed in analytics)
- [ ] ~~Illustration (5)~~ (not needed in analytics)
- [ ] ~~ProductDescription (762)~~ (not needed in analytics)
- [ ] ~~ProductDocument (32)~~ (not needed in analytics)
- [ ] ~~ProductModelIllustration (7)~~ (not needed in analytics)
- [ ] ~~ProductModelProductDescriptionCulture (762)~~ (not needed in analytics)
- [ ] ~~ProductPhoto (101)~~ (not needed in analytics)
- [ ] ~~ProductProductPhoto (504)~~ (not needed in analytics)
- [ ] ~~ProductReview (4)~~ (not needed in analytics)

### Purchasing (0 not done of 5)

- none

### Sales (0 not done of 17)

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

### Person (4 of 4 done)

- [x] Address (19,614)
- [x] CountryRegion (238)
- [x] Person (19,972)
- [x] StateProvince (181)

### Production (15 of 15 done)

- [x] BillOfMaterials (2,679)
- [x] Location (14)
- [x] Product (504)
- [x] ProductCategory (4)
- [x] ProductCostHistory (395)
- [x] ProductInventory (1,069)
- [x] ProductListPriceHistory (395)
- [x] ProductModel (128)
- [x] ProductSubcategory (37)
- [x] ScrapReason (16)
- [x] TransactionHistory (113,443)
- [x] TransactionHistoryArchive (89,253)
- [x] UnitMeasure (38)
- [x] WorkOrder (72,591)
- [x] WorkOrderRouting (67,131)

### Purchasing (5 of 5 done)

- [x] ProductVendor (460)
- [x] PurchaseOrderDetail (8,845)
- [x] PurchaseOrderHeader (4,012)
- [x] ShipMethod (5)
- [x] Vendor (104)

### Sales (17 of 17 done)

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
