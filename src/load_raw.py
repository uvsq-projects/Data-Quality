import csv
from pathlib import Path


DATA_DIR = Path("/opt/project/data")

FILES = {
    "s1/consommation_paris.csv": "raw.consommation_paris",
    "s1/population_paris.csv": "raw.population_paris",
    "s2/consommation_evry.csv": "raw.consommation_evry",
    "s2/population_evry.csv": "raw.population_evry",
    "s3/csp.csv": "raw.csp",
    "s4/iris.csv": "raw.iris",
}


def load_csv(csv_path: Path, table_name: str, cursor) -> None:
    with csv_path.open("r", encoding="cp1252", newline="") as file:
        reader = csv.reader(file)
        columns = next(reader)

        quoted_columns = ", ".join(
            f'"{column}"' for column in columns
        )
        placeholders = ", ".join(["%s"] * len(columns))

        cursor.executemany(
            f"INSERT INTO {table_name} "
            f"({quoted_columns}) VALUES ({placeholders})",
            reader,
        )