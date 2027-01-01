-- Experiment 1, step 1.1: sequential and random primary keys.
-- Run this file 3 times and report the median.
\set ON_ERROR_STOP on
\timing on

DROP TABLE IF EXISTS policy_violations, policy_violations_random;

CREATE TABLE policy_violations (
    violation_id  bigint PRIMARY KEY,
    policy_id     int         NOT NULL,
    resource_name text        NOT NULL,
    resource_type text        NOT NULL,
    severity      text        NOT NULL,
    status        text        NOT NULL,
    detected_at   timestamptz NOT NULL,
    details       text        NOT NULL
);
CREATE TABLE policy_violations_random (LIKE policy_violations INCLUDING ALL);

-- Sequential keys
CHECKPOINT;
SELECT clock_timestamp() AS t0 \gset
INSERT INTO policy_violations
SELECT seq_id, policy_id, resource_name, resource_type, severity, status, detected_at, details
FROM violations_source;
INSERT INTO exp1_results (step, variant, insert_ms, table_bytes, index_bytes)
SELECT 'keys', 'sequential',
       extract(epoch FROM clock_timestamp() - :'t0'::timestamptz) * 1000,
       pg_table_size('policy_violations'), pg_indexes_size('policy_violations');

-- Random keys
CHECKPOINT;
SELECT clock_timestamp() AS t0 \gset
INSERT INTO policy_violations_random
SELECT random_id, policy_id, resource_name, resource_type, severity, status, detected_at, details
FROM violations_source;
INSERT INTO exp1_results (step, variant, insert_ms, table_bytes, index_bytes)
SELECT 'keys', 'random',
       extract(epoch FROM clock_timestamp() - :'t0'::timestamptz) * 1000,
       pg_table_size('policy_violations_random'), pg_indexes_size('policy_violations_random');

SELECT variant, count(*) AS runs,
       round(percentile_cont(0.5) WITHIN GROUP (ORDER BY insert_ms)::numeric) AS median_ms,
       pg_size_pretty(max(table_bytes)) AS table_size,
       pg_size_pretty(max(index_bytes)) AS index_size
FROM exp1_results WHERE step = 'keys' GROUP BY variant ORDER BY variant DESC;
