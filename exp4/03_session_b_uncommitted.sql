-- Session B = T2. Start it BEFORE session A, in its own terminal.
-- It never commits: the server is killed while it waits.
\set ON_ERROR_STOP on
BEGIN;
INSERT INTO crash_violations VALUES (2, 'cluster-202', 'backup-required', 'remediated');
INSERT INTO crash_remediations VALUES (2, 2, 'enable backups');
SELECT * FROM crash_violations;  -- T2 sees its own row
SELECT pg_sleep(600);
COMMIT;
