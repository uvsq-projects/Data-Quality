from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.sdk import TaskGroup


POSTGRES_CONNECTION_ID = "postgres_quality"
RELATIONSHIP_SQL_FILES = [
    ("population_consumption_s1", "relationships/population_to_consumption_s1.sql"),
    ("population_consumption_s2", "relationships/population_to_consumption_s2.sql"),
    ("consumption_iris_s1", "relationships/consumption_to_iris_s1.sql"),
    ("consumption_iris_s2", "relationships/consumption_to_iris_s2.sql"),
    ("clean_population_consumption_s1", "relationships/clean_population_to_consumption_s1.sql"),
    ("clean_population_consumption_s2", "relationships/clean_population_to_consumption_s2.sql"),
    ("clean_consumption_iris_s1", "relationships/clean_consumption_to_iris_s1.sql"),
    ("clean_consumption_iris_s2", "relationships/clean_consumption_to_iris_s2.sql"),
]


with DAG(
    dag_id="4e_clean_quality_relationships",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    template_searchpath=["/opt/project/sql"],
    tags=["quality", "completeness", "diagnostic"],
) as dag:
    require_mapping_normalizer = SQLExecuteQueryOperator(
        task_id="require_mapping_normalizer",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="""
            DO $check$
            BEGIN
                IF to_regprocedure('stage.normalize_text(text)') IS NULL THEN
                    RAISE EXCEPTION
                        'Run 1b_load_raw_and_stage_data before 4e_clean_quality_relationships';
                END IF;
                IF to_regclass('clean.population_paris') IS NULL
                   OR to_regclass('clean.population_evry') IS NULL
                   OR to_regclass(
                       'clean.population_consommation_candidates_paris'
                   ) IS NULL
                   OR to_regclass(
                       'clean.population_consommation_candidates_evry'
                   ) IS NULL
                   OR to_regclass('clean.consommation_paris') IS NULL
                   OR to_regclass('clean.consommation_evry') IS NULL
                   OR to_regclass('clean.consommation_iris_paris') IS NULL
                   OR to_regclass('clean.consommation_iris_evry') IS NULL THEN
                    RAISE EXCEPTION
                        'Run 3_clean_stage_data before 4e_clean_quality_relationships';
                END IF;
            END
            $check$;
        """,
    )

    metric_groups = {}
    for task_id, sql_file in RELATIONSHIP_SQL_FILES:
        group_id = "clean" if task_id.startswith("clean_") else "raw"
        metric_groups.setdefault(group_id, []).append((task_id, sql_file))

    for group_id, metrics in metric_groups.items():
        with TaskGroup(group_id=group_id) as metric_group:
            for task_id, sql_file in metrics:
                SQLExecuteQueryOperator(
                    task_id=task_id,
                    conn_id=POSTGRES_CONNECTION_ID,
                    sql=sql_file,
                )
        require_mapping_normalizer >> metric_group
