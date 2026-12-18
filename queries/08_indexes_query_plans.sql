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

EXPLAIN QUERY PLAN
SELECT name, salary FROM doctors WHERE department_id = 4 ORDER BY salary DESC;

-- partial index: only index the rows we actually query a lot
-- (sqlite still prefers idx_appt_status_fee here since status is its first column, good reminder that the planner decides)
CREATE INDEX IF NOT EXISTS idx_upcoming ON appointments(scheduled_at) WHERE status = 'scheduled';

EXPLAIN QUERY PLAN
SELECT id, scheduled_at FROM appointments WHERE status = 'scheduled' AND scheduled_at >= '2026-07-15';

-- functions on the column can stop an index from being used
EXPLAIN QUERY PLAN
SELECT * FROM appointments WHERE DATE(scheduled_at) = '2026-07-02';

-- rewriting as a range lets the existing (doctor_id, scheduled_at) index help again
EXPLAIN QUERY PLAN
SELECT * FROM appointments WHERE doctor_id = 5 AND scheduled_at >= '2026-07-02' AND scheduled_at < '2026-07-03';
