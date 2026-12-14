from sqlalchemy import text
from db import get_source_engine

engine = get_source_engine()

try:
    with engine.connect() as connection:

        query = text("""
            SELECT
                table_name,
                column_name,
                data_type
            FROM information_schema.columns
            WHERE table_schema = 'shop'
              AND column_name LIKE '%_id'
            ORDER BY table_name, ordinal_position;
        """)

        results = connection.execute(query)

        print("--- ID COLUMNS ---")

        for row in results:
            print(row)

finally:
    engine.dispose()