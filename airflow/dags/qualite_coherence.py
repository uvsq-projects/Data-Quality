from datetime import datetime

from airflow import DAG
from airflow.providers.common.sql.operators.sql import SQLExecuteQueryOperator


POSTGRES_CONNECTION_ID = "postgres_quality"


with DAG(
    dag_id="qualite_coherence",
    start_date=datetime(2026, 11, 1),
    schedule=None,
    catchup=False,
    template_searchpath=["/opt/project/sql"],
    tags=["qualite", "coherence", "stage"],
) as dag:

    create_coherence_views = SQLExecuteQueryOperator(
        task_id="create_coherence_views",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="coherence.sql",
    )

    show_coherence_results = SQLExecuteQueryOperator(
        task_id="show_coherence_results",
        conn_id=POSTGRES_CONNECTION_ID,
        sql="""
        SELECT 'salaires_csp' AS metrique, *
        FROM stage.v_coherence_salaires_csp;

        SELECT 'code_postal_paris' AS metrique, *
        FROM stage.v_coherence_code_postal_paris;

        SELECT 'code_postal_evry' AS metrique, *
        FROM stage.v_coherence_code_postal_evry;

        SELECT 'consommation_paris' AS metrique, *
        FROM stage.v_coherence_consommation_paris;

        SELECT 'consommation_evry' AS metrique, *
        FROM stage.v_coherence_consommation_evry;

        SELECT 'cov_population_paris' AS metrique, *
        FROM stage.v_coherence_cov_population_paris;

        SELECT 'cov_population_evry' AS metrique, *
        FROM stage.v_coherence_cov_population_evry;

        SELECT 'cov_iris_paris' AS metrique, *
        FROM stage.v_coherence_cov_iris_paris;

        SELECT 'cov_iris_evry' AS metrique, *
        FROM stage.v_coherence_cov_iris_evry;

        SELECT 'cov_csp_paris' AS metrique, *
        FROM stage.v_coherence_cov_csp_paris;

        SELECT 'cov_csp_evry' AS metrique, *
        FROM stage.v_coherence_cov_csp_evry;
        """,
    )

    create_coherence_views >> show_coherence_results
