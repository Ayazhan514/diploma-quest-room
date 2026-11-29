
import sqlite3
import re
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent

DB_PATH = BASE_DIR / "questpro.db"
QUERIES_PATH = BASE_DIR / "queries.sql"

if not DB_PATH.exists():
    raise FileNotFoundError("questpro.db табылмады!")

if not QUERIES_PATH.exists():
    raise FileNotFoundError("queries.sql табылмады!")

connection = sqlite3.connect(DB_PATH)

try:
    connection.execute("PRAGMA foreign_keys = ON")

    sql_text = QUERIES_PATH.read_text(encoding="utf-8")

    # SQL комментарийлерін алып тастау
    sql_text = re.sub(
        r"--.*?$",
        "",
        sql_text,
        flags=re.MULTILINE
    )

    # SQL сұраныстарын бөлу
    queries = [
        query.strip()
        for query in sql_text.split(";")
        if query.strip()
    ]

    print("=" * 60)
    print("QUESTPRO SQL QUERIES EXECUTION")
    print("=" * 60)

    if not queries:
        raise ValueError("SQL сұраныстары табылмады!")

    for index, query in enumerate(queries, start=1):

        cursor = connection.execute(query)

        print(f"\n{'=' * 60}")
        print(f"QUERY {index}")
        print("=" * 60)

        columns = [
            description[0]
            for description in cursor.description
        ]

        print(" | ".join(columns))
        print("-" * 60)

        rows = cursor.fetchall()

        if rows:
            for row in rows:
                print(" | ".join(str(value) for value in row))
        else:
            print("Нәтиже табылмады.")

        print(f"\nЖазбалар саны: {len(rows)}")

    print("\n" + "=" * 60)
    print(f"TOTAL EXECUTED QUERIES: {len(queries)}")
    print("ALL SQL QUERIES EXECUTED SUCCESSFULLY")
    print("=" * 60)

except Exception as error:
    print("\nSQL EXECUTION ERROR:", error)
    raise

finally:
    connection.close()
