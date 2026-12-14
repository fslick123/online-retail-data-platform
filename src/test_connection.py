from sqlalchemy import text
from db import get_source_engine, get_warehouse_engine

def test_connections():

    # Test source database
    source_engine = get_source_engine()

    try:
        with source_engine.connect() as connection:
            result = connection.execute(
                text("SELECT COUNT(*) FROM shop.customers")
            )
            print("Total customers:", result.scalar())
            print("Source database connected successfully!")

    except Exception as error:
        print("Source database connection failed:", error)

    finally:
        source_engine.dispose()

    # Test warehouse database
    warehouse_engine = get_warehouse_engine()

    try:
        with warehouse_engine.connect() as connection:
            result = connection.execute(
                text("SELECT current_database()")
            )
            print("Warehouse database:", result.scalar())
            print("Warehouse database connected successfully!")

    except Exception as error:
        print("Warehouse database connection failed:", error)

    finally:
        warehouse_engine.dispose()

if __name__ == "__main__":
    test_connections()