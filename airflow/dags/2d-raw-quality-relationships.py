from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.sdk import TaskGroup


POSTGRES_CONNECTION_ID = "postgres_quality"
RELATIONSHIP_SQL_FILES = {
    "population_consumption": [
        ("s1", "relationships/population_to_consumption_s1.sql"),
        ("s2", "relationships/population_to_consumption_s2.sql"),
    ],
    "consumption_iris": [
        ("s1", "relationships/consumption_to_iris_s1.sql"),
        ("s2", "relationships/consumption_to_iris_s2.sql"),
    ],
}


with DAG(
    dag_id="2d_raw_quality_relationships",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "baseline", "relationships", "raw"],
) as dag:
    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="CREATE SCHEMA IF NOT EXISTS quality;",
    )

    relationship_groups = []
    for group_id, checks in RELATIONSHIP_SQL_FILES.items():
        with TaskGroup(group_id=group_id) as relationship_group:
            for city, sql_file in checks:
                SQLExecuteQueryOperator(
                    task_id=city,
                    conn_id=POSTGRES_CONNECTION_ID,
                    sql=sql_file,
                )
        relationship_groups.append(relationship_group)

    create_quality_schema >> relationship_groups
