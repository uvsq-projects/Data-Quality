# src/database.py
import os
from dotenv import load_dotenv
import psycopg2
from psycopg2.extensions import connection


load_dotenv()


def open_connection() -> connection:
    return psycopg2.connect(
        host     = os.environ["POSTGRES_HOST"],
        port     = os.environ["POSTGRES_PORT"],
        dbname   = os.environ["POSTGRES_DB"],
        user     = os.environ["POSTGRES_USER"],
        password = os.environ["POSTGRES_PASSWORD"],
    )


def close_connection(conn: connection) -> None:
    conn.close()