from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.sdk import TaskGroup


POSTGRES_CONNECTION_ID = "postgres_quality"


with DAG(
    dag_id="2a_raw_quality_completeness",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=['quality', 'baseline', 'completeness', 'raw'],
) as dag:
    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="CREATE SCHEMA IF NOT EXISTS quality;",
    )

    with TaskGroup(group_id="attribute") as attribute_metrics:
        SQLExecuteQueryOperator(
            task_id='attribute_s1_population',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/attribute/s1_population.sql',
        )
        SQLExecuteQueryOperator(
            task_id='attribute_s2_population',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/attribute/s2_population.sql',
        )
        SQLExecuteQueryOperator(
            task_id='attribute_s1_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/attribute/s1_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='attribute_s2_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/attribute/s2_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='attribute_s3_csp',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/attribute/s3_csp.sql',
        )

    with TaskGroup(group_id="density") as density_metrics:
        SQLExecuteQueryOperator(
            task_id='density_s1_population',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/density/s1_population.sql',
        )
        SQLExecuteQueryOperator(
            task_id='density_s2_population',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/density/s2_population.sql',
        )
        SQLExecuteQueryOperator(
            task_id='density_s1_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/density/s1_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='density_s2_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/density/s2_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='density_s3_csp',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/density/s3_csp.sql',
        )

    with TaskGroup(group_id="relation") as relation_metrics:
        SQLExecuteQueryOperator(
            task_id='relation_s1_population',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/relation/s1_population.sql',
        )
        SQLExecuteQueryOperator(
            task_id='relation_s2_population',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/relation/s2_population.sql',
        )
        SQLExecuteQueryOperator(
            task_id='relation_s1_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/relation/s1_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='relation_s2_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/relation/s2_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='relation_s3_csp',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/relation/s3_csp.sql',
        )
        SQLExecuteQueryOperator(
            task_id='relation_s4_iris',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/relation/s4_iris.sql',
        )

    with TaskGroup(group_id="key") as key_metrics:
        SQLExecuteQueryOperator(
            task_id='key_s1_population',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/key/s1_population.sql',
        )
        SQLExecuteQueryOperator(
            task_id='key_s2_population',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/key/s2_population.sql',
        )
        SQLExecuteQueryOperator(
            task_id='key_s1_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/key/s1_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='key_s2_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/key/s2_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='key_s3_csp',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/key/s3_csp.sql',
        )
        SQLExecuteQueryOperator(
            task_id='key_s4_iris',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/completeness/raw/key/s4_iris.sql',
        )

    create_quality_schema >> [attribute_metrics, density_metrics, relation_metrics, key_metrics]
