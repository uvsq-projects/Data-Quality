from datetime import datetime
from pathlib import Path
import sys

from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.providers.postgres.hooks.postgres import PostgresHook


PROJECT_DIR = Path("/opt/project")
sys.path.insert(0, str(PROJECT_DIR / "src"))

from load_raw import DATA_DIR, FILES, load_csv


POSTGRES_CONNECTION_ID = "postgres_quality"


def load_csv_task() -> None:
    connection = PostgresHook(
        postgres_conn_id=POSTGRES_CONNECTION_ID
    ).get_conn()

    try:
        with connection:
            with connection.cursor() as cursor:
                for relative_path, table_name in FILES.items():
                    csv_path = DATA_DIR / relative_path
                    load_csv(csv_path, table_name, cursor)
                    print(f"Loaded {csv_path} into {table_name}")
    finally:
        connection.close()


with DAG(
    dag_id="1b_load_raw_and_stage_data",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=["raw", "stage", "ingestion"],
) as dag:

    create_raw_schema = SQLExecuteQueryOperator(
        task_id="create_raw_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="create/1-raw.sql",
    )

    load_csv_data = PythonOperator(
        task_id="load_csv_data",
        python_callable=load_csv_task,
    )

    create_stage_tables = SQLExecuteQueryOperator(
        task_id="create_stage_tables",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="create/2-stage.sql",
    )

    populate_stage_tables = SQLExecuteQueryOperator(
        task_id="populate_stage_tables",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="create/3-populate-stage.sql",
    )

    create_raw_schema >> [load_csv_data, create_stage_tables]
    [load_csv_data, create_stage_tables] >> populate_stage_tables
