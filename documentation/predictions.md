Status: AI-generated draft, written before any run. Not yet reviewed by the group.

# Predictions

Setup: PostgreSQL 17 in Docker Desktop (WSL2) on a Windows laptop, `shared_buffers` 128 MB unless stated, table `policy_violations` with 3 million rows. At about 200 bytes per row, the table should be roughly 650 MB (500-800 MB). The numbers below are estimates; directions and ratios matter more than absolute values.

## 1. Sequential vs random primary keys

- **Expected:** random keys load 1.3-2.5x slower. Table size is the same (within 1%). The primary key index is about 65 MB with sequential keys and 80-95 MB with random keys (1.25-1.45x).
- **Why:** sequential keys always go to the rightmost B-tree leaf, which PostgreSQL packs to about 90%. Random keys split pages in the middle, leaving them about 70% full, and touch the whole index, causing more cache misses and more full-page images in the WAL. The heap ignores key order. The slowdown is limited because the index nearly fits in 128 MB.
- **Wrong if:** random keys load as fast or faster, the indexes are within 10% of each other, or the table sizes differ clearly. This assumes the primary key exists during the load.

## 2. Zero, one and three secondary indexes

- **Expected:** compared with no secondary index, load time is 1.2-1.7x with one and 1.8-3.5x with three. Total size grows by about 20-90 MB per index, so three indexes add roughly 10-35%. The primary key is present in all cases.
- **Why:** every row needs one extra B-tree insert and extra WAL per index. Columns with few distinct values give small indexes (about 20 MB) because B-tree deduplication merges equal keys; nearly unique columns give the large ones.
- **Wrong if:** three indexes cost less than 1.3x the time, or table size itself (without indexes) changes.

## 3. Index range scan over half the table, cold then warm (`shared_buffers` 1 GB)

- **Expected, if rows are stored in key order:** about 45,000 pages (350 MB) are needed. Cold: almost all are `shared read`, taking about 0.5-3 s, with I/O read time more than half of the total. Warm: almost all are `shared hit`, reads and I/O time are near zero, and the query is 3-10x faster.
- **Why:** the pages fit in 1 GB, so the second run needs no reads. The warm run still spends CPU time on 1.5 million rows, so it is not instant.
- **If rows are not in key order:** the same scan makes up to about 1.5 million page accesses, so hits are high even when cold and the cold run is much slower. The planner may then prefer a sequential or bitmap scan.
- **Wrong if:** the warm run still shows many reads, or is less than 1.5x faster. Check the plan first: a sequential scan of a table this large uses a small ring buffer and would show reads even when warm. Windows may also cache the virtual disk, making "cold" look too fast. I/O time requires `track_io_timing = on`.

## 4. UPDATE of 50% of rows, VACUUM, VACUUM FULL

| Step | Table size | Live tuples | Dead tuples |
|---|---|---|---|
| Before | 1.0x (about 650 MB) | 3.0 M | 0 |
| After UPDATE | about 1.5x (about 975 MB) | 3.0 M | 1.5 M |
| After VACUUM | about 1.5x | 3.0 M | 0 |
| After VACUUM FULL | about 1.0x | 3.0 M | 0 |

- **Why:** under MVCC, an UPDATE writes a new row version and keeps the old one. Pages are already full, so new versions go to the end of the file. VACUUM makes the old space reusable but returns only empty pages at the end of the file, and those now hold live rows. VACUUM FULL rewrites the table and its indexes compactly, under an exclusive lock.
- **Wrong if:** the UPDATE does not grow the table by about half, plain VACUUM shrinks it noticeably, or VACUUM FULL does not return it to about the original size. This assumes one UPDATE statement and no older open transaction, which would stop VACUUM from removing dead rows.

## 5. Crash recovery after SIGKILL

- **Expected:** all of T1's rows survive and none of T2's are visible. Restart takes seconds, longer if much WAL was written since the last checkpoint.
- **Why:** with `synchronous_commit` and `fsync` on, T1's commit returns only after its WAL is flushed. Recovery replays WAL from the last checkpoint. PostgreSQL has no undo phase: T2's rows may be physically restored, but without a commit record they count as aborted. They stay as dead tuples until VACUUM.
- **Log should show, in order:** "database system was interrupted", "database system was not properly shut down; automatic recovery in progress", "redo starts at ...", "redo done at ...", and "database system is ready to accept connections".
- **Wrong if:** any T1 row is missing, any T2 row is visible, or the log shows a clean start with no recovery.
- **Limit of the test:** SIGKILL stops PostgreSQL but not Linux, so the page cache survives. This tests WAL recovery, not protection against power loss.

## Group's own predictions

Rawan and Malak's answers, chosen together from multiple-choice questions before any run:

- Keys: sequential keys will load faster than random keys.
- Secondary indexes: going from 0 to 3 indexes will not change the insert time.
- Dead rows: updating half of the rows will leave the table size on disk unchanged.
- Crash: only the committed transaction will survive.

The group was not asked about caching.
