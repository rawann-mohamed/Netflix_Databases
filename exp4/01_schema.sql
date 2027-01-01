-- Experiment 4: a violation and its remediation action are recorded together.
\set ON_ERROR_STOP on
SHOW fsync;
SHOW synchronous_commit;

DROP TABLE IF EXISTS crash_remediations, crash_violations;
CREATE TABLE crash_violations (
    violation_id  bigint PRIMARY KEY,
    resource_name text NOT NULL,
    policy_name   text NOT NULL,
    status        text NOT NULL
);
CREATE TABLE crash_remediations (
    action_id    bigint PRIMARY KEY,
    violation_id bigint NOT NULL REFERENCES crash_violations,
    action       text NOT NULL
);
CHECKPOINT;
