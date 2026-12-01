from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.sdk import TaskGroup


POSTGRES_CONNECTION_ID = "postgres_quality"


with DAG(
    dag_id="2e_raw_quality_diagnostics",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "baseline", "diagnostics", "raw"],
) as dag:
    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="CREATE SCHEMA IF NOT EXISTS quality;",
    )

    calculate_source_scale = SQLExecuteQueryOperator(
        task_id="s1_vs_s2_consumption_scale",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="diagnostics/s1_vs_s2_consumption_scale.sql",
    )

    with TaskGroup(group_id="person_match_diagnostics") as person_match_diagnostics:
        review_person_matches = SQLExecuteQueryOperator(
            task_id="person_match_review",
            conn_id=POSTGRES_CONNECTION_ID,
            sql="diagnostics/person_match_review.sql",
        )
        detect_duplicates = SQLExecuteQueryOperator(
            task_id="duplicate_detection",
            conn_id=POSTGRES_CONNECTION_ID,
            sql="diagnostics/duplicate_detection.sql",
        )
        review_person_matches >> detect_duplicates

    create_quality_schema >> [calculate_source_scale, person_match_diagnostics]
