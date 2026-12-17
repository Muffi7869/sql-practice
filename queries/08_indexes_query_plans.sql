-- indexes and query plans: what actually changes when you add an index

-- plan before: full scan of appointments to find a patient's visits
EXPLAIN QUERY PLAN
SELECT * FROM appointments WHERE status = 'completed' AND fee > 1000;

-- composite index matching the filter (equality column first, then the range column)
CREATE INDEX IF NOT EXISTS idx_appt_status_fee ON appointments(status, fee);

-- plan after: search using the new index instead of scanning
EXPLAIN QUERY PLAN
SELECT * FROM appointments WHERE status = 'completed' AND fee > 1000;

-- covering index: every column the query needs lives in the index, so the table isn't touched
CREATE INDEX IF NOT EXISTS idx_doctor_dept_salary ON doctors(department_id, salary, name);
