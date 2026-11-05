from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"


CONFORMITY_SQL_FILES = [
    (
        "metric1_format_confirmity",
        "s1_consumption_code_postal",
    ),
    (
        "metric1_format_confirmity",
        "s2_consumption_code_postal",
    ),
    (
        "metric1_format_confirmity",
        "s1_population_csp",
    ),
    (
        "metric1_format_confirmity",
        "s2_population_csp",
    ),
    (
        "metric1_format_confirmity",
        "s1_consumption_id_adr",
    ),
    (
        "metric1_format_confirmity",
        "s2_consumption_id_adr",
    ),
    (
        "metric2_numeric_validity",
        "s1_consumption_nb_kw_jour",
    ),
    (
        "metric2_numeric_validity",
        "s2_consumption_nb_kw_jour",
    ),
    (
        "metric2_numeric_validity",
        "s3_csp_salaries",
    ),
]


with DAG(
    dag_id="quality_conformity",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "conformity"],
) as dag:

    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="""
            CREATE SCHEMA IF NOT EXISTS quality;
        """,
    )

    for metric_folder, object_name in CONFORMITY_SQL_FILES:
        conformity_task = SQLExecuteQueryOperator(
            task_id=f"{metric_folder}_{object_name}",
            conn_id=POSTGRES_CONNECTION_ID,
            sql=(
                f"factors/conformity/"
                f"{metric_folder}/{object_name}.sql"
            ),
        )

        create_quality_schema >> conformity_task