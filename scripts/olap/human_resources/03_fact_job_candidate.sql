-- fact_job_candidate
-- Grain: one row per job candidate.
-- Factless table, resume is kept as a standalone column.

CREATE OR REPLACE TABLE fact_job_candidate AS
SELECT
    row_number() OVER (ORDER BY j.JobCandidateID) AS job_candidate_sk,
    j.JobCandidateID AS job_candidate_id,
    e.employee_sk,
    j.Resume AS resume
FROM oltp.HumanResources.JobCandidate j
LEFT JOIN dim_employee e ON e.business_entity_id = j.BusinessEntityID;
