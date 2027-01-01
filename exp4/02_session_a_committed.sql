-- Session A = T1. Run it while session B is still open.
\set ON_ERROR_STOP on
BEGIN;
INSERT INTO crash_violations VALUES (1, 'cluster-101', 'encryption-required', 'remediated');
INSERT INTO crash_remediations VALUES (1, 1, 'enable encryption');
COMMIT;

-- Evidence of the state just before the crash: T1 is visible, T2 is still open.
SELECT * FROM crash_violations;
SELECT pid, state, xact_start, backend_xid
FROM pg_stat_activity
WHERE backend_xid IS NOT NULL AND pid <> pg_backend_pid();
SELECT pg_current_wal_flush_lsn();
