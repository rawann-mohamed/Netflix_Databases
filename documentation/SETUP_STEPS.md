# Setup and run steps

Run from the main project folder (the one with `docker-compose.yaml`) in **Git Bash**, with Docker Desktop running. The scripts drop and recreate their own tables.

```bash
q() { docker compose exec -T postgres psql -U postgres -d netflix "$@"; }
docker compose up -d
```

## Experiment 1

```bash
q < exp1/01_schema.sql
for i in 1 2 3; do q < exp1/02_keys.sql; done
q -c "DROP TABLE policy_violations_random"
for i in 1 2 3; do q < exp1/03_secondary_indexes.sql; done
```

Cache test. Repeat the middle block three times:

```bash
q -c "ALTER SYSTEM SET shared_buffers='1GB'"

docker compose stop postgres
# Clears the page cache of Docker's Linux VM. It deletes no data.
docker run --rm --privileged --entrypoint sh postgres:17 -c \
  'grep ^Cached /proc/meminfo; sync; echo 3 > /proc/sys/vm/drop_caches; grep ^Cached /proc/meminfo'
docker compose start postgres
sleep 5
q < exp1/04_cache.sql

q -c "ALTER SYSTEM RESET shared_buffers"
docker compose restart postgres
```

Dead rows:

```bash
q < exp1/05_dead_rows.sql
```

## Experiment 4

Terminal 1:

```bash
q < exp4/01_schema.sql
q < exp4/03_session_b_uncommitted.sql    # stays open
```

Terminal 2, while terminal 1 is waiting (define `q` here too):

```bash
q < exp4/02_session_a_committed.sql
docker compose kill -s KILL postgres
docker compose start postgres
sleep 5
q < exp4/04_check_after_restart.sql
docker compose logs postgres --tail 30
```

The raw outputs of our runs are in `results/`.
