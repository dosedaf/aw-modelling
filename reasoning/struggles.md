# Struggles

Append-only record of modelling problems: what was confusing, what was tried, why it did not work, what was chosen. Never rewrite or delete earlier entries — even when the reasoning docs are rewritten or reorganised.

Template:

```
## YYYY-MM-DD — <the question>

Process:
Status: open | resolved

What's confusing:

Options considered:
- A — why it did not work:
- B — why it did not work:
- C —

Resolution:
```

---

## 2026-11-27 — Party model / BusinessEntityID

Process: purchasing, then sales
Status: open

What's confusing: `BusinessEntityID` is one value domain but appears as `PersonID`, `StoreID`, `EmployeeID`, `SalesPersonID`, `VendorID`, and plain `BusinessEntityID`. Joins always succeed and sometimes mean nothing.

Options considered:
- A — fix the party model up front as its own project. Rejected: the dimensional layer does not need a party dimension.
- B — build dimensions per business process and resolve the party locally in each. This is what we did.

Resolution: none for the naming itself. Dimensions resolve the key locally; the naming inconsistency is still unresolved.

---

## 2026-11-27 — Date dimension: full Kimball template vs minimal

Process: purchasing
Status: resolved

What's confusing: the 26-column date template from the toolkit has fiscal columns, holiday flags and week conventions. Do we start from that or from something smaller?

Options considered:
- A — copy the full template. Rejected: most columns would never be used, and fiscal columns assume a fiscal calendar the business does not have.
- B — minimal: date_key, date, year, quarter, month, day, day_of_week, is_weekend.

Resolution: minimal. The date dimension is generated, so columns can be added later without touching the facts.

---

## 2026-11-28 — Purchase order: freight and tax allocation

Process: purchasing
Status: resolved

What's confusing: `Freight` and `TaxAmt` exist only on the header, but the fact is at line grain.

Options considered:
- A — keep a header fact table. Not chosen: line-level margin was the goal.
- B — allocate by share of `LineTotal`. Chosen.
- C — allocate and push the rounding residual onto the largest line so per-PO sums close. Deferred.

Resolution: B, with `DECIMAL(19,4)`. Drift accepted (freight −0.0097, tax −0.0007). Residual still on the next list.

---

## 2026-11-29 — Customer: person, store, or both

Process: sales order
Status: resolved

What's confusing: `Sales.Customer` has `PersonID`, `StoreID`, or both. 701 store-only rows have zero orders. 635 dual rows carry all the reseller orders.

Options considered:
- A — separate `dim_person` and join through the customer. Rejected: extra hop, no benefit at this grain.
- B — flatten person attributes and store name into `dim_customer`. Chosen.
- C — resolve the duplicates now. Deferred.

Resolution: B. `store_name` is not unique (635 names appear twice) but accepted because the fact identifies the customer by `CustomerID`.

---

## 2026-11-29 — Address: snowflake or flatten state province and territory

Process: sales order
Status: resolved

What's confusing: `Address` → `StateProvince` → `Territory` is two levels above the address.

Options considered:
- A — snowflake: three dimensions chained together. Rejected: more joins, and the hierarchy is fixed depth.
- B — flatten both levels into `dim_address`. Chosen.

Resolution: B. Missing keys produce nulls; the hierarchy is not ragged, so that is acceptable. Attributes keep their source order.

---

## 2026-11-29 — Currency rate and special offer: date dimension as outrigger

Process: sales order
Status: resolved

What's confusing: both dimensions carry dates, so they either point at `dim_date` or drop the date attributes.

Options considered:
- A — no date key, keep the raw dates. Rejected: loses the date attributes.
- B — outrigger to `dim_date`. Chosen.

Resolution: B. Outrigger dimensions are permissible; kept for now under the incremental approach.

---

## 2026-11-29 — Sales order fact: salesperson dimension

Process: sales order
Status: resolved

What's confusing: is there a `dim_salesperson`?

Options considered:
- A — build a separate salesperson dimension. Rejected: all 17 salespeople are employees, so it would duplicate `dim_employee`.
- B — point `salesperson_sk` at `dim_employee`. Chosen.

Resolution: B.

---

## 2026-11-30 — Transaction history: which fact shape

Process: transaction history and archive
Status: open

What's confusing: transaction history references another fact table (or a table with measures), and the three target fact tables have different dimensions. Integration is unclear.

Options considered:
- A — three separate transaction history facts, one per order type. Feels like overkill.
- B — flatten the referenced fact's attributes into this fact. Feels stupid.
- C — some kind of generic fact table. Maybe. Not sure.

Resolution: none. Come back after the other fact tables are finished.

---

## 2026-11-30 — Transaction history: conformed dimensions instead of fact to fact

Process: transaction history and archive
Status: open

What's confusing: maybe the reference order columns should join through conformed dimensions rather than pointing at another fact. Know conformed dimensions only at a high level.

Options considered:
- A — keep fact-to-fact references.
- B — add dimensions that can be conformed and join through those.

Resolution: none. Still a thought.

---

## 2026-11-30 — Unit measure codes: local vs global

Process: sales order (dim_product)
Status: open

What's confusing: `size_unit_measure_code` and `weight_unit_measure_code` — Kimball mentioned something about measurements, local vs global units.

Options considered:

Resolution: none. Revisit.

---

## 2026-11-30 — SalesPerson: what is it, and are quota and YTD measures?

Process: sales order
Status: open

What's confusing: what a salesperson is exactly, and whether `SalesQuota`, `SalesYTD`, `SalesLastYear` are measurements or descriptive context.

Options considered:

Resolution: none. Feels unsafe; come back to it.

---

## 2026-11-30 — Scrap reason: own dimension or just a name?

Process: work order
Status: open

What's confusing: scrap reason is literally just a name, and only 729 of 72,591 work orders carry one. Does it deserve a whole dimension?

Options considered:
- A — keep it as a plain attribute on the fact. No strong reason against it, just not where the modelling was going.
- B — give it its own dimension. Chosen for now: it is not a snowflake, it is standalone and it is reused.

Resolution: B for now. Not harmful, but **look for this later.**
