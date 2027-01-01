-- Experiment 1, step 1.3: the same query, cold then warm.
-- Before this file: set shared_buffers to 1GB, stop PostgreSQL, drop the Linux
-- page cache, and start PostgreSQL again.
\set ON_ERROR_STOP on
\timing on

SHOW shared_buffers;
SET track_io_timing = on;
SET max_parallel_workers_per_gather = 0;

-- A sequential scan of a table larger than a quarter of shared_buffers uses a
-- small ring buffer, so it would not stay cached. An index range scan does.
SET enable_seqscan = off;
SET enable_bitmapscan = off;

\echo '=== COLD RUN ==='
EXPLAIN (ANALYZE, BUFFERS)
SELECT severity, count(*), avg(length(details))
FROM policy_violations
WHERE violation_id BETWEEN 1 AND 1500000
GROUP BY severity;

\echo '=== WARM RUN ==='
EXPLAIN (ANALYZE, BUFFERS)
SELECT severity, count(*), avg(length(details))
FROM policy_violations
WHERE violation_id BETWEEN 1 AND 1500000
GROUP BY severity;
