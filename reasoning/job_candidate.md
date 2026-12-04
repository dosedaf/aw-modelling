# job_candidate

## Grain

One row represents a job candidate.

## Dimensions

| column | role |
|---|---|
| job_candidate_sk | surrogate key, generated |
| job_candidate_id | natural key, there is no separate candidate table |
| employee_sk | BusinessEntityID → dim_employee |
| resume | standalone column |

## Measures

None. Factless table.

## Dropped

- modified_date

## Note

If a candidate has no BusinessEntityID, they applied but are not an employee. If they do, they were probably accepted.

## Source

`HumanResources.JobCandidate`

## Fact table

`fact_job_candidate` — built: 13 rows. Factless.

| column | source |
|---|---|
| job_candidate_sk | generated |
| job_candidate_id | JobCandidate.JobCandidateID |
| employee_sk | JobCandidate.BusinessEntityID → dim_employee, NULL when not hired |
| resume | JobCandidate.Resume |

Checks: 13 rows, 11 employee nulls (applied, not hired), 2 with an employee.
