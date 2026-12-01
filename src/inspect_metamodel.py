import argparse
import json
from pathlib import Path
import re

from database import close_connection, open_connection


SQL_FILE = (
    Path(__file__).parent.parent
    / "sql"
    / "inspect"
    / "metamodel.sql"
)
MAX_COLUMN_WIDTH = 36


def print_result(cursor, query: str, result_number: int, full_details: bool) -> None:
    cursor.execute(query)
    columns = [description[0] for description in cursor.description]
    rows = cursor.fetchall()
    match = re.search(r"\bFROM\s+([\w.]+)", query, flags=re.IGNORECASE)
    source = match.group(1) if match else "query"
    print(f"\nResult {result_number}: {source} ({len(rows)} row(s))")

    values = []
    for row in rows:
        formatted_row = []
        for column, value in zip(columns, row):
            if column == "details":
                count = len(value) if isinstance(value, (list, dict)) else 0
                rendered = f"{count} record(s)"
            else:
                rendered = "" if value is None else str(value)
            formatted_row.append(rendered)
        values.append(formatted_row)

    widths = [
        min(
            MAX_COLUMN_WIDTH,
            max([len(column)] + [len(row[index]) for row in values]),
        )
        for index, column in enumerate(columns)
    ]
    separator = "-+-".join("-" * width for width in widths)

    def format_cell(value: str, width: int) -> str:
        if len(value) > width:
            value = value[: width - 1] + "…"
        return value.ljust(width)

    print(separator)
    print(" | ".join(format_cell(column, width) for column, width in zip(columns, widths)))
    print(separator)
    for row in values:
        print(" | ".join(format_cell(value, width) for value, width in zip(row, widths)))
    print(separator)
    print(f"Rows: {len(rows)}")

    if full_details and "details" in columns:
        detail_index = columns.index("details")
        id_index = columns.index("measurement_id") if "measurement_id" in columns else None
        print("\nFull measurement details:")
        for row in rows:
            measurement_id = row[id_index] if id_index is not None else "unknown"
            details = json.dumps(row[detail_index], ensure_ascii=False, indent=2, default=str)
            print(f"\nMeasurement {measurement_id}:\n{details}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Inspect the quality metadata model.")
    parser.add_argument(
        "--full-details",
        action="store_true",
        help="Print complete JSON details for every metric measurement.",
    )
    args = parser.parse_args()

    connection = open_connection()
    try:
        with connection.cursor() as cursor:
            sql = SQL_FILE.read_text(encoding="utf-8")
            queries = [query.strip() for query in sql.split(";") if query.strip()]
            for result_number, query in enumerate(queries, start=1):
                print_result(cursor, query, result_number, args.full_details)
    finally:
        close_connection(connection)


if __name__ == "__main__":
    main()
