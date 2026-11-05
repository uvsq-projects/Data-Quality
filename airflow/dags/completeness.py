from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"


COMPLETENESS_SQL_FILES = [
    (
        "metric1_attribute_completeness",
        "s1_population",
    ),
    (
        "metric1_attribute_completeness",
        "s2_population",
    ),
    (
        "metric1_attribute_completeness",
        "s1_consumption",
    ),
    (
        "metric1_attribute_completeness",
        "s2_consumption",
    ),
    (
        "metric1_attribute_completeness",
        "s3_csp",
    ),
    (
        "metric2_record_density",
        "s1_population",
    ),
    (
        "metric2_record_density",
        "s2_population",
    ),
    (
        "metric2_record_density",
        "s1_consumption",
    ),
    (
        "metric2_record_density",
        "s2_consumption",
    ),
    (
        "metric2_record_density",
        "s3_csp",
    ),
    (
        "metric3_relation_completeness",
        "s1_population",
    ),
    (
        "metric3_relation_completeness",
        "s1_consumption",
    ),
    (
        "metric3_relation_completeness",
        "s2_population",
    ),
    (
        "metric3_relation_completeness",
        "s2_consumption",
    ),
    (
        "metric3_relation_completeness",
        "s3_csp",
    ),
    (
        "metric3_relation_completeness",
        "s4_iris",
    ),
]


with DAG(
    dag_id="quality_completeness",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "completeness"],
) as dag:

    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="""
            CREATE SCHEMA IF NOT EXISTS quality;
        """,
    )

    metric_tasks = []

    for metric_folder, object_name in COMPLETENESS_SQL_FILES:
        task_id = f"{metric_folder}_{object_name}"

        metric_task = SQLExecuteQueryOperator(
            task_id=task_id,
            conn_id=POSTGRES_CONNECTION_ID,
            sql=(
                f"factors/completeness/"
                f"{metric_folder}/{object_name}.sql"
            ),
        )

        create_quality_schema >> metric_task
        metric_tasks.append(metric_task)