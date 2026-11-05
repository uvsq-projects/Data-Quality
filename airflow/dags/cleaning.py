from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"


CLEANING_SQL_FILES = [
    "1-csp.sql",
    "2-iris.sql",
    "3-consumption.sql",
    "4-population.sql",
    "5-consumption-iris-mappings.sql",
]


with DAG(
    dag_id="clean_stage_data",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    template_searchpath=["/opt/project/sql"],
    tags=["clean", "quality"],
) as dag:
    create_clean_tables = SQLExecuteQueryOperator(
        task_id="create_clean_tables",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="create/4-clean.sql",
    )

    clean_csp = SQLExecuteQueryOperator(
        task_id="clean_csp",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="clean/1-csp.sql",
    )
    clean_iris = SQLExecuteQueryOperator(
        task_id="clean_iris",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="clean/2-iris.sql",
    )
    clean_consumption = SQLExecuteQueryOperator(
        task_id="clean_consumption",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="clean/3-consumption.sql",
    )
    clean_population = SQLExecuteQueryOperator(
        task_id="clean_population",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="clean/4-population.sql",
    )
    clean_mappings = SQLExecuteQueryOperator(
        task_id="clean_consumption_iris_mappings",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="clean/5-consumption-iris-mappings.sql",
    )

create_clean_tables >> [clean_csp, clean_iris, clean_consumption]
[clean_csp, clean_consumption] >> clean_population
[clean_iris, clean_consumption, clean_population] >> clean_mappings