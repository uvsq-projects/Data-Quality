from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"
SQL_FILES = [
    "s3_csp_salary_order",
    "s1_consumption_postal_code",
    "s2_consumption_postal_code",
    "s1_consumption_positive_value",
    "s2_consumption_positive_value",
]


with DAG(
    dag_id="quality_consistency",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "consistency"],
) as dag:
    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="CREATE SCHEMA IF NOT EXISTS quality;",
    )

    for name in SQL_FILES:
        task = SQLExecuteQueryOperator(
            task_id=name,
            conn_id=POSTGRES_CONNECTION_ID,
            sql=f"factors/consistency/metric1_integrity_rules/{name}.sql",
        )
        create_quality_schema >> task
