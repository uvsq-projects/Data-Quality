from pathlib import Path

from database import close_connection, open_connection


SQL_FILE = (
    Path(__file__).parent.parent
    / "sql"
    / "inspect"
    / "completeness.sql"
)


def print_result(cursor, query: str) -> None:
    cursor.execute(query)

    columns = [description[0] for description in cursor.description]
    rows = cursor.fetchall()

    values = [
        ["" if value is None else str(value) for value in row]
        for row in rows
    ]

    widths = [
        max(
            [len(column)]
            + [len(row[index]) for row in values]
        )
        for index, column in enumerate(columns)
    ]

    separator = "-+-".join("-" * width for width in widths)

    print(f"\n{query}")
    print(separator)
    print(
        " | ".join(
            column.ljust(width)
            for column, width in zip(columns, widths)
        )
    )
    print(separator)

    for row in values:
        print(
            " | ".join(
                value.ljust(width)
                for value, width in zip(row, widths)
            )
        )

    print(separator)
    print(f"Rows: {len(rows)}")


def main() -> None:
    connection = open_connection()

    try:
        with connection.cursor() as cursor:
            sql = SQL_FILE.read_text(encoding="utf-8")

            queries = [
                query.strip()
                for query in sql.split(";")
                if query.strip()
            ]

            for query in queries:
                print_result(cursor, query)
    finally:
        close_connection(connection)


if __name__ == "__main__":
    main()
