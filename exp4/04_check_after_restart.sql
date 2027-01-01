-- Run after the crash and restart. Expected: T1 (id 1) only.
SELECT * FROM crash_violations ORDER BY violation_id;
SELECT * FROM crash_remediations ORDER BY action_id;
SELECT t.id AS transaction_no,
       EXISTS (SELECT 1 FROM crash_violations v WHERE v.violation_id = t.id)   AS violation_found,
       EXISTS (SELECT 1 FROM crash_remediations r WHERE r.violation_id = t.id) AS remediation_found
FROM (VALUES (1), (2)) AS t(id);
