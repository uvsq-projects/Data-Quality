# Energy Data Quality Pipeline

An Airflow and PostgreSQL project for assessing and improving energy-consumption data from Paris and Évry-Courcouronnes. It loads six CSV sources, creates typed and cleaned layers, measures data quality before and after cleaning, and builds annual consumption targets.

## Pipeline

The orchestrator (`0_orchestrator`) runs independent DAGs in parallel and waits where dependencies require it:

1. `1a` creates and seeds the quality metamodel while `1b` loads raw data and prepares stage tables.
2. `2a` to `2e` measure raw quality by factor; `2f` stores the baseline measurements.
3. `3` cleans the data.
4. `4a` builds target tables while `4b` to `4e` measure clean quality; `4f` runs final diagnostics after those measures finish.

The inspected run stored 48 pre-clean measurements (45 scored measurements and 3 diagnostics) and 45 post-clean measurements. The 45 scored measurements are compared across both phases.

## Repository layout

- `airflow/dags/`: orchestration, ingestion, quality, cleaning, target, and diagnostic DAGs.
- `data/s1/` to `data/s4/`: the six source CSV files.
- `sql/create/`: raw, stage, clean, target, and metamodel schemas, plus shared quality helpers.
- `sql/clean/`: data cleaning transformations.
- `sql/factors/`: one explicit SQL query per metric, source object, and raw or clean layer.
- `sql/relationships/` and `sql/diagnostics/`: relationship, review, comparison, and measurement queries.
- `sql/seed/`: metamodel definitions and cleaning proposals.
- `sql/inspect/` and `src/`: inspection queries and Python commands.
- `rapport.md`: project report.

## Setup and run

1. Copy `.env.example` to `.env`. Set the PostgreSQL database name, user, password, and host port. Use `localhost` for `POSTGRES_HOST` when running inspection commands from your computer.
2. Start PostgreSQL and Airflow:

   ```bash
   docker compose up -d
   ```

3. Open Airflow at <http://localhost:8080>, unpause the DAGs if needed, and trigger `0_orchestrator`.

To stop the services while retaining database data:

```bash
docker compose down
```

To reset the database and delete all stored data:

```bash
docker compose down -v
docker compose up -d
```

## Inspect data

Install the Python dependencies to run inspection commands from the host:

```bash
python -m pip install -r requirements.txt
```

Examples:

```bash
python src/inspect_raw.py
python src/inspect_stage.py
python src/inspect_clean.py
python src/inspect_target.py
python src/inspect_metamodel.py
```

Other commands inspect completeness, coherence, accuracy, relationships, and diagnostics. The scripts read connection settings from `.env`. Add `--full-details` to `inspect_metamodel.py` to print measurement details.

## Modify the pipeline

- **Add a metric:** create separate queries under `sql/factors/<factor>/<raw|clean>/<metric>/`, add them to the matching DAGs, then update the result adapters and inspection query.
- **Add a cleaning step:** add SQL under `sql/clean/`, define needed clean tables in `sql/create/4-clean.sql`, then add the task and dependencies in `airflow/dags/3-cleaning.py`.
- **Add a DAG:** create it under `airflow/dags/` and add its trigger and dependencies in `airflow/dags/0-orchestrator.py`.

Airflow DAGs use the `postgres_quality` connection configured by Docker Compose and read SQL from `/opt/project/sql`.
