
import sqlite3
from pathlib import Path

# 1. Файлдардың орналасуы
BASE_DIR = Path(__file__).resolve().parent

DB_PATH = BASE_DIR / "questpro.db"
SCHEMA_PATH = BASE_DIR / "schema.sql"

# 2. SQL схемасының бар екенін тексеру
if not SCHEMA_PATH.exists():
    raise FileNotFoundError("schema.sql файлы табылмады!")

# 3. Деректер қорына қосылу
connection = sqlite3.connect(DB_PATH)

try:
    # 4. Сыртқы кілттерді қосу
    connection.execute("PRAGMA foreign_keys = ON")

    # 5. SQL схемасын оқу
    schema = SCHEMA_PATH.read_text(encoding="utf-8")

    # 6. SQL командаларын орындау
    connection.executescript(schema)

    # 7. Құрылған кестелерді алу
    tables = connection.execute("""
        SELECT name
        FROM sqlite_master
        WHERE type = 'table'
        AND name NOT LIKE 'sqlite_%'
        ORDER BY name
    """).fetchall()

    print("=" * 45)
    print("QUESTPRO DATABASE CREATED SUCCESSFULLY")
    print("=" * 45)

    print("\nҚұрылған кестелер:")

    for index, table in enumerate(tables, start=1):
        print(f"{index}. {table[0]}")

    print(f"\nЖалпы кестелер саны: {len(tables)}")

    # 8. Сыртқы кілттерді тексеру
    foreign_keys = connection.execute(
        "PRAGMA foreign_key_check"
    ).fetchall()

    if not foreign_keys:
        print("Foreign Key Check: PASSED")
    else:
        print("Foreign Key Check: FAILED")
        print(foreign_keys)

    connection.commit()

except Exception as error:
    connection.rollback()
    print("Қате:", error)
    raise

finally:
    connection.close()
