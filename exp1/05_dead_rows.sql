-- Experiment 1, step 1.4: dead rows after updating half of the table.
\set ON_ERROR_STOP on
\timing on

-- Autovacuum is off for this table only, so it cannot clean up mid-test.
ALTER TABLE policy_violations SET (autovacuum_enabled = false);
VACUUM (ANALYZE) policy_violations;

PREPARE measure AS
SELECT pg_size_pretty(pg_table_size('policy_violations'))   AS table_size,
       pg_size_pretty(pg_indexes_size('policy_violations')) AS index_size,
       n_live_tup, n_dead_tup
FROM pg_stat_user_tables WHERE relname = 'policy_violations';

\echo '=== BEFORE ==='
EXECUTE measure;

UPDATE policy_violations SET status = 'reviewed' WHERE violation_id % 2 = 0;
SELECT pg_stat_force_next_flush();
\echo '=== AFTER UPDATE ==='
EXECUTE measure;

VACUUM (VERBOSE) policy_violations;
SELECT pg_stat_force_next_flush();
\echo '=== AFTER VACUUM ==='
EXECUTE measure;

VACUUM (FULL, ANALYZE) policy_violations;
SELECT pg_stat_force_next_flush();
\echo '=== AFTER VACUUM FULL ==='
EXECUTE measure;

ALTER TABLE policy_violations RESET (autovacuum_enabled);
