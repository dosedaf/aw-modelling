# Struggles

Append-only record of modelling problems: what was confusing, what was tried, why it did not work, what was chosen. Never rewrite or delete earlier entries, even when the reasoning docs are rewritten or reorganised.

Template:

```
## YYYY-MM-DD: <the question>

Process:
Status: open | resolved

What's confusing:

Options considered:
- A: why it did not work:
- B: why it did not work:
- C:

Resolution:
```

---

## 2026-11-27: Party model / BusinessEntityID

Process: purchasing, then sales
Status: open

What's confusing: `BusinessEntityID` is one value domain but appears as `PersonID`, `StoreID`, `EmployeeID`, `SalesPersonID`, `VendorID`, and plain `BusinessEntityID`. Joins always succeed and sometimes mean nothing.

Options considered:
- A: fix the party model up front as its own project. Rejected: the dimensional layer does not need a party dimension.
- B: build dimensions per business process and resolve the party locally in each. This is what we did.

Resolution: none for the naming itself. Dimensions resolve the key locally; the naming inconsistency is still unresolved.

---

## 2026-11-27: Date dimension: full Kimball template vs minimal

Process: purchasing
Status: resolved

What's confusing: the 26-column date template from the toolkit has fiscal columns, holiday flags and week conventions. Do we start from that or from something smaller?

Options considered:
- A: copy the full template. Rejected: most columns would never be used, and fiscal columns assume a fiscal calendar the business does not have.
- B: minimal: date_key, date, year, quarter, month, day, day_of_week, is_weekend.

Resolution: minimal. The date dimension is generated, so columns can be added later without touching the facts.

---

## 2026-11-28: Purchase order: freight and tax allocation

Process: purchasing
Status: resolved

What's confusing: `Freight` and `TaxAmt` exist only on the header, but the fact is at line grain.

Options considered:
- A: keep a header fact table. Not chosen: line-level margin was the goal.
- B: allocate by share of `LineTotal`. Chosen.
- C: allocate and push the rounding residual onto the largest line so per-PO sums close. Deferred.

Resolution: B, with `DECIMAL(19,4)`. Drift accepted (freight −0.0097, tax −0.0007). Residual still on the next list.

---

## 2026-11-29: Customer: person, store, or both

Process: sales order
Status: resolved

What's confusing: `Sales.Customer` has `PersonID`, `StoreID`, or both. 701 store-only rows have zero orders. 635 dual rows carry all the reseller orders.

Options considered:
- A: separate `dim_person` and join through the customer. Rejected: extra hop, no benefit at this grain.
- B: flatten person attributes and store name into `dim_customer`. Chosen.
- C: resolve the duplicates now. Deferred.

Resolution: B. `store_name` is not unique (635 names appear twice) but accepted because the fact identifies the customer by `CustomerID`.

---

## 2026-11-29: Address: snowflake or flatten state province and territory

Process: sales order
Status: resolved

What's confusing: `Address` → `StateProvince` → `Territory` is two levels above the address.

Options considered:
- A: snowflake: three dimensions chained together. Rejected: more joins, and the hierarchy is fixed depth.
- B: flatten both levels into `dim_address`. Chosen.

Resolution: B. Missing keys produce nulls; the hierarchy is not ragged, so that is acceptable. Attributes keep their source order.

---

## 2026-11-29: Currency rate and special offer: date dimension as outrigger

Process: sales order
Status: resolved

What's confusing: both dimensions carry dates, so they either point at `dim_date` or drop the date attributes.

Options considered:
- A: no date key, keep the raw dates. Rejected: loses the date attributes.
- B: outrigger to `dim_date`. Chosen.

Resolution: B. Outrigger dimensions are permissible; kept for now under the incremental approach.

---

## 2026-11-29: Sales order fact: salesperson dimension

Process: sales order
Status: resolved

What's confusing: is there a `dim_salesperson`?

Options considered:
- A: build a separate salesperson dimension. Rejected: all 17 salespeople are employees, so it would duplicate `dim_employee`.
- B: point `employee_sk` at `dim_employee`. Chosen.

Resolution: B.

---

## 2026-11-30: Transaction history: which fact shape

Process: transaction history and archive
Status: open

What's confusing: transaction history references another fact table (or a table with measures), and the three target fact tables have different dimensions. Integration is unclear.

Options considered:
- A: three separate transaction history facts, one per order type. Feels like overkill.
- B: flatten the referenced fact's attributes into this fact. Feels stupid.
- C: some kind of generic fact table. Maybe. Not sure.

Resolution: none. Come back after the other fact tables are finished.

---

## 2026-11-30: Transaction history: conformed dimensions instead of fact to fact

Process: transaction history and archive
Status: open

What's confusing: maybe the reference order columns should join through conformed dimensions rather than pointing at another fact. Know conformed dimensions only at a high level.

Options considered:
- A: keep fact-to-fact references.
- B: add dimensions that can be conformed and join through those.

Resolution: none. Still a thought.

---

## 2026-11-30: Unit measure codes: local vs global

Process: sales order (dim_product)
Status: open

What's confusing: `size_unit_measure_code` and `weight_unit_measure_code`. Kimball mentioned something about measurements, local vs global units.

Options considered:

Resolution: none. Revisit.

---

## 2026-11-30: SalesPerson: what is it, and are quota and YTD measures?

Process: sales order
Status: open

What's confusing: what a salesperson is exactly, and whether `SalesQuota`, `SalesYTD`, `SalesLastYear` are measurements or descriptive context.

Options considered:

Resolution: none. Feels unsafe; come back to it.

---

## 2026-11-30: Scrap reason: own dimension or just a name?

Process: work order
Status: open

What's confusing: scrap reason is literally just a name, and only 729 of 72,591 work orders carry one. Does it deserve a whole dimension?

Options considered:
- A: keep it as a plain attribute on the fact. No strong reason against it, just not where the modelling was going.
- B: give it its own dimension. Chosen for now: it is not a snowflake, it is standalone and it is reused.

Resolution: B for now. Not harmful, but **look for this later.**

---

## 2026-12-01: Transaction history dimensions: drill-across, conformance, all or only the important ones

Process: transaction history and archive, specifically `fact_sales_order_transaction_history`
Status: resolved

Raw session: [session_2026-12-01_transaction_history_drill_across.md](session_2026-12-01_transaction_history_drill_across.md)

What's confusing:

- `Production.TransactionHistory` is still in the source system. It has `ReferenceOrderID` and `TransactionType` (W/P/S), so the same column points at a different table depending on the type. A fact pointing at a fact.
- The referenced order tables are already built as facts in OLAP: `fact_purchase_order_detail`, `fact_sales_order_detail`, `fact_work_order`. Transaction history is not built.
- Transaction history has no dimensions of its own. Only the reference key, the type, the date, the product, `Quantity` and `ActualCost`.
- Without the referenced order, a transaction history row cannot say who bought, from whom, in what territory, at what currency. Something has to be brought in.
- The open question: bring in every dimension the source order tables can supply, or only the ones that look important, customer and salesperson.

The moments it turned, in the user's words:

- Turn 1, on the setup: "it's like a soon to be fact table is pointing to soon to be fact table".
- Turn 1, on why no project context: "that's going to ... overshadow my thinking process".
- Turn 3, on conformance: "I just think every single thing is conformed like those two literally means the same thing".
- Turn 4, on the layer mistake: "I don't understand the joint ... transaction history to the fact the table because those two are not in the same place".
- Turn 6, on the grain: "will it hurt the grain though like the grain will just change to like an order to a salesperson right".

Realizations, in the order they happened:

1. Drill-across is not "join the two facts and sum". Each fact is aggregated to the common grain in its own subquery first, then joined on the conformed keys, then summed. Join first and it double counts.
2. Conformance is narrower than "same column name": same members, same keys. Only the intersection of the two dimension sets can be drilled across. The conformed set is capped by the poorest participant.
3. Fact grain and query grain are different things. Fact grain is fixed by the model. Query grain is the group-by of one result set. Drill-across picks a level of the second, it never changes the first.
4. A dimension key changes the grain only when it is many-valued relative to the event. A 1:1 key is context and does not multiply rows.
5. Therefore removing a dimension key does not change the grain and never merges rows, because the degenerate key still separates them. What it removes is a question and a drill-across path, permanently.
6. "Import" means carrying a foreign key, not copying attributes. One column each.
7. Transaction history has measures, so it is a fact and not an event dimension. Checked before the design could go further.
8. `Quantity` on transaction history and `Quantity` on the order fact are not automatically redundant. It depends on the grain and on the capture moment. If both are line grain but captured at different times they can still differ. Never sum both in the same query.
9. `ActualCost` is missing from at least one of the referenced order facts. For that type it is not derivable, so transaction history's `ActualCost` is genuinely its own measure. The three subtype facts are asymmetric in measures, and that is accepted.
10. No supertype is being built. Three separate subtype facts, one per type. That is the point of the split: it removes the polymorphic reference.
11. "Everything is conformed because transaction history points at the order" mixes two different things. `ReferenceOrderID` is a degenerate dimension, not a conformed dimension. Conformance only begins with customer, salesperson and the rest.
12. The decisive correction: transaction history is in the source system, the facts are in OLAP. There is no transaction-history-to-fact join at all. The reference is resolved at ETL time against the source order header and detail, which yields natural keys, which are then looked up in the existing OLAP dimensions.
13. So conformance is produced by both facts resolving their natural keys against the same OLAP dimension tables. Not by the pointer, and not by importing from the other fact.
14. Why take every dimension and not only customer and salesperson: carrying one key costs a column and no rows. Dropping one costs a reload to restore and closes a drill-across path. The only dimension not to take is one finer than the transaction row, because that fans out and double counts.

Where the agent drifted (lost context):

- Turn 1 assumed a drill-across between two built facts, because the words "fact table" were used. Transaction history was still in the source system. That assumption produced a whole answer at the wrong layer.
- Assumed the three subtype facts would be reassembled into a supertype, and argued about ragged unions. The user was not building a supertype.
- Invented a "same table, archived" temporal-state framing. The later context ruled it out: transaction history is a source ledger that references orders, not an archive of the order fact.
- Explained that conformance requires reusing `dim_customer`, as if building a second customer dimension were a real option. To the user this was obvious and read as being talked down to.
- Produced an order-of-operations list that was not asked for, which buried the one thing that was asked: why take all dimensions.
- Kept offering option menus when the user asked for a reason.
- Root cause: the user deliberately withheld project context in turn 1 so the project's own reasoning would not steer the discussion. The agent filled the gap with generic dimensional-modelling assumptions instead of asking the one question that mattered: is transaction history in the source system or already in OLAP.
- The second miss: even after the user said "I am not trying to make a super type", the earlier supertype framing kept shaping the answer.

Options considered:

- A: keep fact-to-fact references. Rejected: the pointer is the problem being solved.
- B: flatten every referenced fact's attributes into transaction history. Rejected: duplicates the facts and still needs the pointer.
- C: build one conformed order header dimension that all three order types roll up to, with type as an attribute, then have transaction history and the three facts reference it. Textbook fix for a polymorphic reference. Not chosen. The user does not want a supertype. The price is per-type availability and no single resolver for `ReferenceOrderID`.
- D: split transaction history into three subtype facts, one per type. Chosen. Purchase order is built, sales order is the one being built.
- D1: import only customer and salesperson. Loses territory, currency, address, and every drill-across that needs them.
- D2: import every dimension available at the transaction row's grain. Chosen.

Resolution:

- `fact_sales_order_transaction_history` is a subtype fact, one row per transaction history record (`ReferenceOrderLineID` is present, so line grain).
- Dimensions are harvested from the source `SalesOrderHeader` and `SalesOrderDetail` at ETL time, not from `fact_sales_order_detail`, and each natural key is resolved against the existing OLAP dimension.
- Take every dimension available at that grain, not only customer and salesperson. The grain argument does not require it, the permanence argument does. Carrying is one column, dropping is a reload and a closed join path.
- The only exclusion is a dimension finer than the transaction row, because it multiplies rows.
- `Quantity` stays. It is the ledger value, not a duplicate of the order fact's quantity. It must never be summed together with the order fact's quantity in the same query.
- `ActualCost` stays. Where the referenced order fact lacks it, it is transaction history's own measure. The asymmetry across the three subtype facts is accepted.
- No supertype and no conformed order dimension. `ReferenceOrderID` stays a degenerate key with no resolver.

Left open:

- `reasoning/fact_sales_order_transaction_history.md` still says "Candidate imports: customer, salesperson, territory. Starting with customer and salesperson only." That contradicts this resolution. Not edited in this session. **look for this later.**
- The same doc declares the grain as "a customer buying a specific product from a salesperson", which is the `fact_sales_order_detail` grain, not the transaction record grain. The session used the transaction record grain. Conflict, not resolved. **look for this later.**
- `reference_order_id` and `reference_order_line_id` are currently dropped after the join, so the degenerate key does not survive into the built fact. That closes the by-order link between the transaction fact and the order fact. Not discussed in the session. **look for this later.**
- Whether the purchase order subtype should be re-checked against the same all-dims rule. It already carries most of them, but the rule was not restated for it.

---

## 2026-12-01 — Dimension key naming

Process: all
Status: open

What's confusing: three suffixes are in use. Surrogate keys use `_sk`, natural keys use `_id`, and date keys use `_key`. Nothing says which one a column is unless you already know.

Options considered:

Resolution: none. Decide a consistent convention.

---

## 2026-12-01 — Work order routing grain and ProductID

Process: work order routing
Status: open

What's confusing: does ProductID belong in the grain? Not sure what defines a grain here, whether it comes from the dimensions or from the key. If it comes from the key, the grain is right, because the routing already carries the context.

Options considered:

Resolution: none.

---

## 2026-12-01 — Work order routing natural key

Process: work order routing
Status: open

What's confusing: is `work_order_id` the natural key, or does the key need to revolve around the operations? Probably an operation key, but not sure.

Options considered:

Resolution: `work_order_id` for now, revisit.

---

## 2026-12-01 — EmployeeDepartmentHistory: fact, dimension, or type 2?

Process: employee department history
Status: resolved

What's confusing: the table has no measures, so is it a fact, a dimension, or the source for a type 2 `dim_employee`?

Options considered:
- A: build it as a type 2 version of `dim_employee`, with valid from and valid to. Deferred to a later version of the project.
- B: build it as a standalone factless fact table, one row per assignment interval. Chosen for v1.

Resolution: B for now. The type 2 `dim_employee` idea is recorded in `reasoning/dim_employee.md` and in `reasoning/employee_department_history.md`.

---

## 2026-12-02 — Special offer: dimension or fact?

Process: sales order
Status: resolved

What's confusing: `Sales.SpecialOffer` is built as `dim_special_offer`, but it may be a fact table instead.

Options considered:

Resolution: it is a dimension. `discount_pct`, `min_qty` and `max_qty` are descriptive context, not measures.

---

## 2026-12-02 — Salesperson: separate dimension

Process: sales
Status: resolved

What's confusing: should salesperson attributes live on `dim_employee` or in their own dimension?

Options considered:
- A: add salesperson columns to `dim_employee`. Rejected: only 17 of 290 employees are salespeople, so most rows would be null.
- B: separate `dim_salesperson`, same natural key, different role. Chosen.

Resolution: B. No Kimball citation, this is a personal call. `dim_salesperson` is not built yet.

---

## 2026-12-02 — Salesperson reversed: looks like a fact

Process: sales
Status: open

What's confusing: `Sales.SalesPerson` carries SalesQuota, Bonus, CommissionPct, SalesYTD and SalesLastYear, plus TerritoryID. That looks like a fact or snapshot, not a dimension.

Options considered:

Resolution: on hold. The earlier decision to build `dim_salesperson` is not acted on.

---

## 2026-12-02 — Sales reason bridge fans out the sales fact

Process: sales
Status: open

What's confusing: `SalesOrderHeaderSalesReason` is many to one order, but `fact_sales_order_detail` is at line grain. Joining duplicates lines for orders with 2 or 3 reasons.

Options considered:
- A: join anyway, accept fan-out. Rejected, measures double count.
- B: pick one reason per order, keep one FK.
- C: separate factless fact at order and reason grain.

Resolution: on hold.

---

## 2026-12-05: Can the order number be the only conformed dimension?

Process: sales
Status: open

What's confusing: `fact_sales_order_detail` carries `sales_order_id` as a degenerate dimension. `fact_sales_order_reason` carries `sales_order_id` and `sales_reason_sk`. Is `sales_order_id` enough as the only conformed dimension between them, or must the header dimensions be copied onto the reason fact?

Options considered:
- A: `sales_order_id` only. It aligns both facts at order grain. It carries no attributes, so the reason fact can only be grouped by order unless the line fact is also in the query. User considered this acceptable, then moved away from it.
- B: copy the header dimension keys (date, customer, territory, salesperson, ...) onto the reason fact at ETL. The reason fact becomes independently sliceable. Duplicates keys and adds an ETL path that must resolve the same natural keys to the same surrogate keys as the line fact.

What's still unclear:
- Whether drill across by `sales_order_id` alone loses customer/date slicing. Those are functionally determined by the order and are already on the line side of the merge, so it works while the line fact is in the query. That is a dependency, not a hard loss.
- Revenue beside a multivalued reason fans out. Conformed dimensions do not fix this; only an allocation weight, a count, or keeping revenue at order grain does.

Resolution: none. User leaned to B at the end of the session.

---

## 2026-12-05 — Drill-across, degenerate key, and a factless participant

Process: sales
Status: open

What's confusing: in a drill-across, is the degenerate dimension the "first participant", and does aggregation make it unique? Two facts share a repeated order-level degenerate key, and one side is factless (order plus reason). At day grain the degenerate key is aggregated away. At order grain it is a group-by key, so it is unique per side and the join is 1:1, but the factless side's measure is order-reason pairs, not orders, so what it contributes at that grain is unclear.

Options considered:
- A: group both sides by the degenerate key (order) and join 1:1, factless side contributes `count(*)`.
- B: group both sides by date and drop the degenerate key.
- C: drill across only where a real conformed dimension exists, and treat the factless fact as a separate count.

Resolution: open.

---

## 2026-12-05 — Salesperson flattens into dim_employee

Process: sales
Status: resolved

What's confusing: separate `dim_salesperson`, a fact, or columns on `dim_employee`.

Options considered:
- A: separate `dim_salesperson`.
- B: treat `Sales.SalesPerson` as a fact.
- C: import the salesperson columns into `dim_employee`, accept nulls for the 273 non-salespeople. Chosen.

Resolution: C for now. Recorded as possibly wrong.
