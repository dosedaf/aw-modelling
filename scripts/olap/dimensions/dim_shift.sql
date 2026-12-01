-- dim_shift
-- Grain: one row per HumanResources.Shift.

CREATE OR REPLACE TABLE dim_shift AS
SELECT row_number() OVER (ORDER BY ShiftID) AS shift_sk,
       ShiftID AS shift_id,
       Name AS name,
       StartTime AS start_time,
       EndTime AS end_time
FROM oltp.HumanResources.Shift;
