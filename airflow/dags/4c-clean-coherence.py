from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.sdk import TaskGroup


POSTGRES_CONNECTION_ID = "postgres_quality"


with DAG(
    dag_id="4c_clean_quality_coherence",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=['quality', 'coherence'],
) as dag:
    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="CREATE SCHEMA IF NOT EXISTS quality;",
    )

    create_quality_helpers = SQLExecuteQueryOperator(
        task_id="create_quality_helpers",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="create/7-quality-helpers.sql",
    )
    create_quality_schema >> create_quality_helpers

    with TaskGroup(group_id="format") as format_metrics:
        SQLExecuteQueryOperator(
            task_id='clean_format_s1_consumption_code_postal',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/format/s1_consumption_code_postal.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_format_s1_consumption_id_adr',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/format/s1_consumption_id_adr.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_format_s2_consumption_code_postal',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/format/s2_consumption_code_postal.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_format_s2_consumption_id_adr',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/format/s2_consumption_id_adr.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_format_s2_population_csp',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/format/s2_population_csp.sql',
        )

    with TaskGroup(group_id="numeric") as numeric_metrics:
        SQLExecuteQueryOperator(
            task_id='clean_numeric_s1_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/numeric/s1_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_numeric_s2_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/numeric/s2_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_numeric_s3_csp',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/numeric/s3_csp.sql',
        )

    with TaskGroup(group_id="positive") as positive_metrics:
        SQLExecuteQueryOperator(
            task_id='clean_integrity_s1_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/positive/integrity_s1_consumption.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_integrity_s2_consumption',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/positive/integrity_s2_consumption.sql',
        )

    with TaskGroup(group_id="salary_order") as salary_order_metrics:
        SQLExecuteQueryOperator(
            task_id='clean_integrity_s3_csp',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/salary_order/integrity_s3_csp.sql',
        )

    with TaskGroup(group_id="uniqueness") as uniqueness_metrics:
        SQLExecuteQueryOperator(
            task_id='clean_uniqueness_s1_consumption_id_adr',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/uniqueness/s1_consumption_id_adr.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_uniqueness_s1_population_id_personne',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/uniqueness/s1_population_id_personne.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_uniqueness_s2_consumption_id_adr',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/uniqueness/s2_consumption_id_adr.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_uniqueness_s2_population_id_personne',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/uniqueness/s2_population_id_personne.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_uniqueness_s3_csp_id_csp',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/uniqueness/s3_csp_id_csp.sql',
        )
        SQLExecuteQueryOperator(
            task_id='clean_uniqueness_s4_iris_composite',
            conn_id=POSTGRES_CONNECTION_ID,
            sql='factors/coherence/clean/uniqueness/s4_iris_composite.sql',
        )

    create_quality_helpers >> [format_metrics, numeric_metrics, positive_metrics, salary_order_metrics, uniqueness_metrics]
