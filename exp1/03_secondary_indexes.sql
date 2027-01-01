-- Experiment 1, step 1.2: 0, 1 and 3 secondary indexes, sequential keys.
-- Run this file 3 times and report the median.
\set ON_ERROR_STOP on
\timing on

-- 0 secondary indexes
DROP INDEX IF EXISTS pv_policy_idx, pv_detected_idx, pv_resource_idx;
TRUNCATE policy_violations;
CHECKPOINT;
SELECT clock_timestamp() AS t0 \gset
INSERT INTO policy_violations
SELECT seq_id, policy_id, resource_name, resource_type, severity, status, detected_at, details
FROM violations_source;
INSERT INTO exp1_results (step, variant, insert_ms, table_bytes, index_bytes)
SELECT 'indexes', '0', extract(epoch FROM clock_timestamp() - :'t0'::timestamptz) * 1000,
       pg_table_size('policy_violations'), pg_indexes_size('policy_violations');

-- 1 secondary index: find violations of one policy
TRUNCATE policy_violations;
CREATE INDEX pv_policy_idx ON policy_violations (policy_id);
CHECKPOINT;
SELECT clock_timestamp() AS t0 \gset
INSERT INTO policy_violations
SELECT seq_id, policy_id, resource_name, resource_type, severity, status, detected_at, details
FROM violations_source;
INSERT INTO exp1_results (step, variant, insert_ms, table_bytes, index_bytes)
SELECT 'indexes', '1', extract(epoch FROM clock_timestamp() - :'t0'::timestamptz) * 1000,
       pg_table_size('policy_violations'), pg_indexes_size('policy_violations');

-- 3 secondary indexes: also by time and by resource
TRUNCATE policy_violations;
CREATE INDEX pv_detected_idx ON policy_violations (detected_at);
CREATE INDEX pv_resource_idx ON policy_violations (resource_name, status);
CHECKPOINT;
SELECT clock_timestamp() AS t0 \gset
INSERT INTO policy_violations
SELECT seq_id, policy_id, resource_name, resource_type, severity, status, detected_at, details
FROM violations_source;
INSERT INTO exp1_results (step, variant, insert_ms, table_bytes, index_bytes)
SELECT 'indexes', '3', extract(epoch FROM clock_timestamp() - :'t0'::timestamptz) * 1000,
       pg_table_size('policy_violations'), pg_indexes_size('policy_violations');

SELECT variant AS secondary_indexes, count(*) AS runs,
       round(percentile_cont(0.5) WITHIN GROUP (ORDER BY insert_ms)::numeric) AS median_ms,
       pg_size_pretty(max(table_bytes + index_bytes)) AS total_size
FROM exp1_results WHERE step = 'indexes' GROUP BY variant ORDER BY variant;

-- Leave the table with its primary key only for the next steps.
DROP INDEX pv_policy_idx, pv_detected_idx, pv_resource_idx;
VACUUM (ANALYZE) policy_violations;
