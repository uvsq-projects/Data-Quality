from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


with DAG(
    dag_id="1a_quality_metamodel",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "metadata"],
) as dag:
    create_metamodel = SQLExecuteQueryOperator(
        task_id="create_quality_metamodel",
        conn_id="postgres_quality",
        sql="create/6-quality-metamodel.sql",
    )

    seed_metamodel = SQLExecuteQueryOperator(
        task_id="seed_quality_metamodel",
        conn_id="postgres_quality",
        sql="seed/quality-metamodel.sql",
    )

    create_metamodel >> seed_metamodel
