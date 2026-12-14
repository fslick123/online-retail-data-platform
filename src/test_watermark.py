from sqlalchemy import text
from db import get_warehouse_engine

engine = get_warehouse_engine()

try:
    with engine.connect() as conn:

        result = conn.execute(
            text("""
                SELECT *
                FROM control.etl_watermarks
            """)
        )

        print("Watermark table connected successfully!")

        for row in result:
            print(row)

finally:
    engine.dispose()