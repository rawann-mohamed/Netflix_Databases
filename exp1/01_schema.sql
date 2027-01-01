-- Experiment 1, step 1.0: environment, source data and results table.
-- All data is synthetic. Netflix has not published its real schema.
\set ON_ERROR_STOP on
\timing on

SELECT version();
SHOW shared_buffers;
SHOW fsync;
SHOW synchronous_commit;

DROP TABLE IF EXISTS violations_source, exp1_results;

CREATE TABLE exp1_results (
    step        text,
    variant     text,
    insert_ms   numeric,
    table_bytes bigint,
    index_bytes bigint,
    measured_at timestamptz DEFAULT clock_timestamp()
);

-- Every load copies these same rows, so only the tested factor changes.
-- random_id is a hash of the row number: same type as seq_id, random order,
-- and identical in every repetition.
CREATE TABLE violations_source AS
SELECT n                                  AS seq_id,
       hashint8extended(n, 42)            AS random_id,
       (hashint8extended(n, 1) & 4095)::int AS policy_id,
       'cluster-' || (hashint8extended(n, 2) & 1023) AS resource_name,
       (ARRAY['table','database','cluster'])[1 + (n % 3)] AS resource_type,
       (ARRAY['low','medium','high','critical'])[1 + (hashint8extended(n, 3) & 3)::int] AS severity,
       (ARRAY['open','notified','remediated'])[1 + (n % 3)] AS status,
       timestamptz '2026-01-01 00:00+00' + n * interval '1 second' AS detected_at,
       'Policy check failed: ' || md5(n::text) || md5((n + 1)::text) AS details
FROM generate_series(1::bigint, 3000000) AS n;

ANALYZE violations_source;
SELECT count(*) AS rows, count(DISTINCT random_id) AS distinct_random_ids
FROM violations_source;
