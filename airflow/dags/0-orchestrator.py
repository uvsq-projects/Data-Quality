from datetime import datetime, timedelta

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator
from airflow.providers.standard.operators.empty import EmptyOperator
from airflow.providers.standard.operators.trigger_dagrun import TriggerDagRunOperator
from airflow.sdk import TaskGroup


def trigger_pipeline_dag(task_id: str, target_dag_id: str) -> TriggerDagRunOperator:
    return TriggerDagRunOperator(
        task_id=task_id,
        trigger_dag_id=target_dag_id,
        conf={"pipeline_run_id": "{{ dag_run.conf.get('pipeline_run_id', run_id) }}"},
        wait_for_completion=True,
        execution_timeout=timedelta(minutes=30),
        poke_interval=5,
        allowed_states=["success"],
        failed_states=["failed"],
        fail_when_dag_is_paused=True,
    )


with DAG(
    dag_id="0_orchestrator",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    is_paused_upon_creation=False,
    max_active_runs=1,
    template_searchpath=["/opt/project/sql"],
    tags=["orchestrator", "quality"],
) as dag:
    with TaskGroup(group_id="1_parallel_inputs", tooltip="Metamodel and raw/stage load run together") as parallel_inputs:
        trigger_pipeline_dag("run_1a_quality_metamodel", "1a_quality_metamodel")
        trigger_pipeline_dag("run_1b_raw_and_stage", "1b_load_raw_and_stage_data")

    prepare_quality_objects = SQLExecuteQueryOperator(
        task_id="prepare_quality_schema_and_helpers",
        conn_id="postgres_quality",
        sql="create/7-quality-helpers.sql",
    )

    raw_baseline_ids = [
        "2a_raw_quality_completeness",
        "2b_raw_quality_coherence",
        "2c_raw_quality_accuracy",
        "2d_raw_quality_relationships",
        "2e_raw_quality_diagnostics",
    ]
    with TaskGroup(group_id="2_raw_baseline", tooltip="Raw quality factors run in parallel") as raw_baseline_parallel:
        raw_baseline_tasks = [
            trigger_pipeline_dag(f"run_{dag_id}", dag_id)
            for dag_id in raw_baseline_ids
        ]
        capture_baseline = trigger_pipeline_dag(
            "capture_baseline_measurements",
            "2f_capture_raw_quality_baseline",
        )
        raw_baseline_tasks >> capture_baseline

    cleaning = trigger_pipeline_dag("run_cleaning", "3_clean_stage_data")

    with TaskGroup(group_id="4_post_clean", tooltip="Target, quality factors, then final diagnostics") as post_clean:
        target = trigger_pipeline_dag("run_4a_target_tables", "4a_build_target_tables")
        completeness = trigger_pipeline_dag("run_4b_clean_completeness", "4b_clean_quality_completeness")
        coherence = trigger_pipeline_dag("run_4c_clean_coherence", "4c_clean_quality_coherence")
        accuracy = trigger_pipeline_dag("run_4d_clean_accuracy", "4d_clean_quality_accuracy")
        relationships = trigger_pipeline_dag("run_4e_clean_relationships", "4e_clean_quality_relationships")
        diagnostics = trigger_pipeline_dag("run_4f_clean_diagnostics", "4f_clean_quality_diagnostics")
        [completeness, coherence, accuracy, relationships] >> diagnostics

    pipeline_complete = EmptyOperator(task_id="pipeline_complete")

    parallel_inputs >> prepare_quality_objects >> raw_baseline_parallel >> cleaning >> post_clean
    post_clean >> pipeline_complete
