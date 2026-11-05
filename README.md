# Data Quality Pipeline

This project loads the S1-S4 CSV sources into PostgreSQL, maps them into
typed tables, cleans the data, computes quality metrics, and builds the target
tables. Python is used for database access, CSV loading, and inspection;
database transformations are kept in SQL files.

## Project structure

```text
data/              Source CSV files (s1, s2, s3, s4)
src/               Database, loading, and inspection Python scripts
sql/create/        Raw, stage, clean, and target table definitions
sql/clean/         Cleaning and normalization SQL
sql/factors/       Quality metric SQL files
sql/inspect/       Inspection queries
airflow/dags/      Airflow pipelines
docker-compose.yml PostgreSQL and Airflow services
```

## Configuration

Copy `.env.example` to `.env` and set the PostgreSQL values:

```env
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=data_quality
POSTGRES_USER=
POSTGRES_PASSWORD=
```

## Run the project with Docker

From the repository root:

```powershell
docker compose up -d
docker compose ps
```

Airflow is available at <http://localhost:8080>. The PostgreSQL service is
available on the port configured by `POSTGRES_PORT`.

The Airflow connection used by all DAGs is `postgres_quality`. Docker creates
this connection automatically from the PostgreSQL variables in `.env`.

Run the pipelines in this order:

1. `load_raw_and_stage_data`
2. `clean_stage_data`
3. `build_target_tables`
4. The quality DAGs, such as `quality_completeness`,
   `quality_conformity`, `quality_heterogeneity`, `quality_duplicates`, and
   `quality_consistency`

Each DAG is manual (`schedule=None`). Trigger it from the Airflow UI. The
cleaning and target DAGs are repeatable: they recreate or truncate their
managed tables before inserting data.

To stop the services:

```powershell
docker compose down
```

To stop them and delete the PostgreSQL volume:

```powershell
docker compose down -v
```

## Run inspection scripts

Install the local Python dependencies in a virtual environment:

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

Run an inspection script from the repository root:

```powershell
python src\inspect_raw.py
python src\inspect_stage.py
python src\inspect_clean.py
python src\inspect_target.py
python src\inspect_completeness.py
python src\inspect_conformity.py
python src\inspect_heterogeneity.py
python src\inspect_duplicates.py
python src\inspect_consistency.py
```

The inspection scripts read their SQL from `sql/inspect/`, print aligned
results, and close the database connection when finished.

## Add a quality factor or metric

1. Create a directory under the appropriate factor category:

   ```text
   sql/factors/<category>/<metric_name>/
   ```

2. Add one SQL file per required source or metric query. Metric SQL should
   create or replace a view in the `quality` schema and should not contain
   Python code. Use `CREATE SCHEMA IF NOT EXISTS quality` when the SQL can be
   run independently.

3. Add each file to the corresponding DAG list. For example, in
   `airflow/dags/completeness.py` add a tuple containing the metric folder and
   SQL object name:

   ```python
   ("metric4_new_metric", "s1_population"),
   ```

   The DAG then executes:

   ```text
   sql/factors/completeness/metric4_new_metric/s1_population.sql
   ```

4. Add the metric queries to an inspection file under `sql/inspect/`, and add
   that inspection file to the matching `src/inspect_*.py` script if a new
   inspection script is needed.

5. Trigger the quality DAG and run the inspection script to verify the view
   and its result.

Keep metric names, SQL file names, and Airflow `task_id` values unique.

## Add a cleaning step

1. Add a numbered SQL file under `sql/clean/`, for example:

   ```text
   sql/clean/6-new-normalization.sql
   ```

2. Put all cleaning logic in that SQL file. Use the `clean` tables as the
   output layer, preserve source values where possible, and document
   deterministic imputations or unit conversions in SQL comments.

3. Add a `SQLExecuteQueryOperator` to
   `airflow/dags/cleaning.py`:

   ```python
   clean_new_data = SQLExecuteQueryOperator(
       task_id="clean_new_data",
       conn_id=POSTGRES_CONNECTION_ID,
       sql="clean/6-new-normalization.sql",
   )
   ```

4. Add the correct dependencies. A task must run after every table it reads
   has been created or cleaned. For example:

   ```python
   clean_consumption >> clean_new_data
   clean_new_data >> clean_mappings
   ```

5. If the step needs a new table, define it in `sql/create/4-clean.sql`
   before the cleaning task runs, and add it to `sql/inspect/clean.sql`.

Do not mix SQL transformations into Python DAG code. The DAG should only
orchestrate SQL files and declare dependencies.

## Add a DAG pipeline

Create a Python file under `airflow/dags/`. A SQL-based pipeline normally uses
this pattern:

```python
from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import (
    SQLExecuteQueryOperator,
)


with DAG(
    dag_id="my_pipeline",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality"],
) as dag:
    run_sql = SQLExecuteQueryOperator(
        task_id="run_sql",
        conn_id="postgres_quality",
        sql="path/to/file.sql",
    )
```

Use `/opt/project/sql` paths inside Airflow because Docker mounts the local
`sql/` directory there. Add explicit dependencies with `>>`, keep tasks
idempotent, and use the existing `postgres_quality` connection.

Validate a new DAG before triggering it:

```powershell
python -m py_compile airflow\dags\my_pipeline.py
git diff --check
```

## Target tables

`build_target_tables` creates:

- `target.consommation_iris_paris`
- `target.consommation_iris_evry`
- `target.consommation_csp`

The target SQL normalizes IRIS identifiers with `LOWER(TRIM(...))` and
calculates annual consumption as `AVG(nb_kw_jour) * 365`.