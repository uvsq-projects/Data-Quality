from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"
SQL_FILES = [
    ("metric1_key_uniqueness", "s1_population_id_personne"),
    ("metric1_key_uniqueness", "s2_population_id_personne"),
    ("metric1_key_uniqueness", "s1_consumption_id_adr"),
    ("metric1_key_uniqueness", "s2_consumption_id_adr"),
    ("metric1_key_uniqueness", "s3_csp_id_csp"),
    ("metric2_duplicate_rate", "s1_population"),
    ("metric2_duplicate_rate", "s2_population"),
    ("metric2_duplicate_rate", "s1_consumption"),
    ("metric2_duplicate_rate", "s2_consumption"),
]


with DAG(
    dag_id="quality_duplicates",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "duplicates"],
) as dag:
    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="CREATE SCHEMA IF NOT EXISTS quality;",
    )

    for folder, name in SQL_FILES:
        task = SQLExecuteQueryOperator(
            task_id=f"{folder}_{name}",
            conn_id=POSTGRES_CONNECTION_ID,
            sql=f"factors/duplicates/{folder}/{name}.sql",
        )
        create_quality_schema >> task
