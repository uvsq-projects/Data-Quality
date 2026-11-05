from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"
SQL_FILES = [
    ("metric1_plausibility", "s1_consumption_nb_kw_jour"),
    ("metric1_plausibility", "s2_consumption_nb_kw_jour"),
    ("metric1_plausibility", "s3_csp_salaire_moyen"),
    ("metric2_source_scale_difference", "s1_vs_s2_consumption"),
]


with DAG(
    dag_id="quality_heterogeneity",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "heterogeneity"],
) as dag:
    create_quality_schema = SQLExecuteQueryOperator(
        task_id="create_quality_schema",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="CREATE SCHEMA IF NOT EXISTS quality;",
    )

    for folder, name in SQL_FILES:
        task = SQLExecuteQueryOperator(
            task_id=f"{folder}_{name}",
            conn_id=POSTGRES_CONNECTION_ID,
            sql=f"factors/heterogeneity/{folder}/{name}.sql",
        )
        create_quality_schema >> task
