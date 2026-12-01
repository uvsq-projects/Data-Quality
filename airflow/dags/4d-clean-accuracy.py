from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.sdk import TaskGroup


POSTGRES_CONNECTION_ID = "postgres_quality"


with DAG(
    dag_id="4d_clean_quality_accuracy",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=['quality', 'accuracy', 'postal-code'],
) as dag:
    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="CREATE SCHEMA IF NOT EXISTS quality;",
    )

    with TaskGroup(group_id="postal_city") as postal_city_metrics:
        SQLExecuteQueryOperator(
            task_id='clean_accuracy_s1_postal_city',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/accuracy/clean/postal_city/s1_postal_city.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_accuracy_s2_postal_city',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/accuracy/clean/postal_city/s2_postal_city.sql',
        )

    create_quality_schema >> [postal_city_metrics]
