from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


with DAG(
    dag_id="4a_build_target_tables",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=["target", "quality"],
) as dag:
    build_target_tables = SQLExecuteQueryOperator(
        task_id="build_target_tables",
        conn_id="postgres_quality",
        sql="create/5-target.sql",
    )
