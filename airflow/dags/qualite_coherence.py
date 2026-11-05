import pendulum

from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator


with DAG(
    dag_id="qualite_coherence",
    start_date=pendulum.datetime(2026, 1, 1, tz="UTC"),
    schedule=None,
    catchup=False,
    tags=["qualite-donnees", "coherence"],
) as dag:

    evaluation_coherence = BashOperator(
        task_id="evaluation_coherence",
        bash_command="""
        set -e

        sqlite3 /home/ilias_hlm/qualite_donnees/qualite.db \
        < /home/ilias_hlm/qualite_donnees/sql/coherence.sql

        sqlite3 -header -column \
        /home/ilias_hlm/qualite_donnees/qualite.db \
        "SELECT * FROM Resultats_Qualite
         WHERE Facteur = 'Coherence';"
        """,
    )
