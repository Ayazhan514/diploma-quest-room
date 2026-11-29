
import sqlite3
from pathlib import Path

# Файлдардың орналасуы
BASE_DIR = Path(__file__).resolve().parent

DB_PATH = BASE_DIR / "questpro.db"
SEED_PATH = BASE_DIR / "seed.sql"

# SQL файлын тексеру
if not DB_PATH.exists():
    raise FileNotFoundError(
        "questpro.db табылмады! Алдымен create_db.py іске қос."
    )

if not SEED_PATH.exists():
    raise FileNotFoundError("seed.sql файлы табылмады!")

# Деректер қорына қосылу
connection = sqlite3.connect(DB_PATH)

try:
    connection.execute("PRAGMA foreign_keys = ON")

    # SQL файлын оқу
    seed_script = SEED_PATH.read_text(encoding="utf-8")

    # Тест деректерін енгізу
    connection.executescript(seed_script)

    print("=" * 50)
    print("QUESTPRO TEST DATA INSERTED SUCCESSFULLY")
    print("=" * 50)

    # Әр кестедегі жазбалар санын тексеру
    tables = [
        "roles",
        "users",
        "quests",
        "rooms",
        "time_slots",
        "bookings",
        "payments",
        "reviews",
        "equipment",
        "room_equipment"
    ]

    print("\nКестелердегі жазбалар саны:\n")

    for table in tables:
        count = connection.execute(
            f"SELECT COUNT(*) FROM {table}"
        ).fetchone()[0]

        print(f"{table}: {count}")

    # Сыртқы кілттерді тексеру
    foreign_keys = connection.execute(
        "PRAGMA foreign_key_check"
    ).fetchall()

    print("\nFOREIGN KEY CHECK:")

    if not foreign_keys:
        print("PASSED - барлық байланыстар дұрыс")
    else:
        print("FAILED - байланыс қатесі табылды")
        print(foreign_keys)

    print("\nDATABASE SEEDING COMPLETED!")

except Exception as error:
    connection.rollback()
    print("ҚАТЕ:", error)
    raise

finally:
    connection.close()
