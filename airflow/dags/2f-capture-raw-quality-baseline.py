from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"


with DAG(
    dag_id="2f_capture_raw_quality_baseline",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "baseline", "capture"],
) as dag:
    build_metric_results = SQLExecuteQueryOperator(
        task_id="build_metric_results",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="diagnostics/metric-results-before-clean.sql",
    )

    store_measurements = SQLExecuteQueryOperator(
        task_id="store_before_clean_measurements",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="diagnostics/store_measurements_before_clean.sql",
    )

    build_metric_results >> store_measurements
