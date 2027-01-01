# Aurora PostgreSQL and Elasticsearch at Netflix

Pre-Final Project, Database Research and Internals, Arab Academy for Science and Technology

| Name | ID |
|---|---|
| Rawan Mohamed Ismail | 221006089 |
| Malak Wael Ghabn | 221004011 |

**Start with the report:** `documentation/Netflix Databases - Pre-Final Project Report.pdf`. It contains the research, the trade-off analysis and both experiments.

## Contents

| Path | What it is |
|---|---|
| `documentation/` | The report, the predictions written before the runs, and the setup steps |
| `docker-compose.yaml` | PostgreSQL 17 and Adminer, a web page for viewing the tables |
| `exp1/` | SQL for Experiment 1: keys, secondary indexes, caching and dead rows |
| `exp4/` | SQL for Experiment 4: crash recovery |
| `results/` | Raw outputs of our runs |
| `screenshots/` | Screenshots used in the report |

## Running the experiments

1. Start Docker Desktop. Port 5432 and port 8080 must be free.
2. Open Git Bash in this folder and run `docker compose up -d`.
3. Follow `documentation/SETUP_STEPS.md`, running every command from this folder.

To view the tables, open http://localhost:8080 and choose PostgreSQL. Server: `postgres`, username: `postgres`, password: `netflix_local`, database: `netflix`.

The tables and data are synthetic. Times will differ on another computer.
