from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"


with DAG(
    dag_id="4f_clean_quality_diagnostics",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=["diagnostic", "non-scoring"],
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

    detect_duplicates = SQLExecuteQueryOperator(
        task_id="duplicate_detection",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="diagnostics/duplicate_detection.sql",
    )

    before_after_quality = SQLExecuteQueryOperator(
        task_id="before_after_quality",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="diagnostics/before_after_quality.sql",
    )

    review_person_matches = SQLExecuteQueryOperator(
        task_id="person_match_review",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="diagnostics/person_match_review.sql",
    )

    build_after_clean_metric_results = SQLExecuteQueryOperator(
        task_id="build_after_clean_metric_results",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="diagnostics/metric-results-after-clean.sql",
    )

    store_after_clean_measurements = SQLExecuteQueryOperator(
        task_id="store_after_clean_measurements",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="diagnostics/store_measurements_after_clean.sql",
    )

    create_quality_schema >> [calculate_source_scale, review_person_matches]
    review_person_matches >> detect_duplicates
    calculate_source_scale >> before_after_quality
    [before_after_quality, detect_duplicates, review_person_matches] >> build_after_clean_metric_results
    build_after_clean_metric_results >> store_after_clean_measurements
