
import logging
import time
from datetime import timedelta

import pandas as pd
from sqlalchemy import text

from db import get_source_engine, get_warehouse_engine

from pathlib import Path
# --------------------------------------------------
# PIPELINE CONFIGURATION
# --------------------------------------------------

TABLE_CONFIG = {
    "addresses": {
        "primary_key": "address_id",
        "load_type": "incremental"
    },
    "categories": {
        "primary_key": "category_id",
        "load_type": "full"
    },
    "customers": {
        "primary_key": "customer_id",
        "load_type": "incremental"
    },
    "products": {
        "primary_key": "product_id",
        "load_type": "full"
    },
    "orders": {
        "primary_key": "order_id",
        "load_type": "incremental"
    },
    "order_items": {
        "primary_key": "order_item_id",
        "load_type": "incremental"
    },
    "payments": {
        "primary_key": "payment_id",
        "load_type": "incremental"
    }
}

CHUNK_SIZE = 1000
MAX_RETRIES = 3
LOOKBACK_DAYS = 1

# --------------------------------------------------
# LOGGING CONFIGURATION
# --------------------------------------------------

from pathlib import Path

LOG_DIR = Path(__file__).resolve().parent.parent / "logs"
LOG_DIR.mkdir(parents=True, exist_ok=True)

logging.basicConfig(
    filename=str(LOG_DIR / "etl_pipeline.log"),
    level=logging.INFO,
    format="%(asctime)s - %(levelname)s - %(message)s"
)

logger = logging.getLogger(__name__)

# Also display logs in the terminal.
console = logging.StreamHandler()
console.setLevel(logging.INFO)
logger.addHandler(console)

# --------------------------------------------------
# UPSERT FUNCTION
# --------------------------------------------------

def upsert_dataframe(warehouse_conn, table, df, primary_key):

    if df.empty:
        return 0

    df = df.astype(object).where(pd.notna(df), None)

    columns = list(df.columns)

    column_names = ", ".join(f'"{col}"' for col in columns)

    placeholders = ", ".join(f":{col}" for col in columns)

    update_columns = [
        col for col in columns if col != primary_key
    ]

    update_clause = ", ".join(
        f'"{col}" = EXCLUDED."{col}"'
        for col in update_columns
    )

    sql = f"""
        INSERT INTO staging."{table}" ({column_names})
        VALUES ({placeholders})
        ON CONFLICT ("{primary_key}")
        DO UPDATE SET {update_clause}
    """

    records = df.to_dict(orient="records")

    warehouse_conn.execute(text(sql), records)

    return len(records)

# --------------------------------------------------
# LOAD ONE TABLE
# --------------------------------------------------

def load_table(source_engine, warehouse_engine, table, config):

    primary_key = config["primary_key"]
    load_type = config["load_type"]

    logger.info("Starting table: %s", table)

    for attempt in range(1, MAX_RETRIES + 1):

        try:
            rows_loaded = 0
            max_updated_at = None

            # One warehouse transaction per table.
            with warehouse_engine.begin() as warehouse_conn:

                if load_type == "full":

                    logger.info("Full load selected for %s", table)

                    warehouse_conn.execute(
                        text(f'TRUNCATE TABLE staging."{table}"')
                    )

                    watermark = None

                else:

                    logger.info(
                        "Incremental load selected for %s",
                        table
                    )

                    watermark = warehouse_conn.execute(
                        text("""
                            SELECT last_updated_at
                            FROM control.etl_watermarks
                            WHERE table_name = :table_name
                        """),
                        {"table_name": table}
                    ).scalar()

                    if watermark is not None:
                        watermark = watermark - timedelta(
                            days=LOOKBACK_DAYS
                        )

                # Build source query.
                query = f'SELECT * FROM shop."{table}"'

                params = {}

                if load_type == "incremental" and watermark is not None:
                    query += " WHERE updated_at >= :watermark"
                    params["watermark"] = watermark

                query += f' ORDER BY updated_at, "{primary_key}"'

                # Extract data from source and load in chunks.
                with source_engine.connect() as source_conn:

                    chunks = pd.read_sql_query(
                        text(query),
                        source_conn,
                        params=params,
                        chunksize=CHUNK_SIZE
                    )

                    for chunk in chunks:

                        if chunk.empty:
                            continue

                        chunk_max = chunk["updated_at"].max()

                        if pd.notna(chunk_max):

                            chunk_max = pd.Timestamp(
                                chunk_max
                            ).to_pydatetime()

                            if (
                                max_updated_at is None
                                or chunk_max > max_updated_at
                            ):
                                max_updated_at = chunk_max

                        inserted = upsert_dataframe(
                            warehouse_conn,
                            table,
                            chunk,
                            primary_key
                        )

                        rows_loaded += inserted

                # Save watermark after successful loading.
                warehouse_conn.execute(
                    text("""
                        INSERT INTO control.etl_watermarks (
                            table_name,
                            last_updated_at,
                            last_loaded_at,
                            rows_loaded
                        )
                        VALUES (
                            :table_name,
                            :last_updated_at,
                            CURRENT_TIMESTAMP,
                            :rows_loaded
                        )
                        ON CONFLICT (table_name)
                        DO UPDATE SET
                            last_updated_at = COALESCE(
                                EXCLUDED.last_updated_at,
                                control.etl_watermarks.last_updated_at
                            ),
                            last_loaded_at = CURRENT_TIMESTAMP,
                            rows_loaded = EXCLUDED.rows_loaded
                    """),
                    {
                        "table_name": table,
                        "last_updated_at": max_updated_at,
                        "rows_loaded": rows_loaded
                    }
                )

            logger.info(
                "Successfully loaded %s: %s rows",
                table,
                rows_loaded
            )

            return

        except Exception as error:

            logger.exception(
                "Attempt %s failed for %s: %s",
                attempt,
                table,
                error
            )

            if attempt == MAX_RETRIES:

                logger.error(
                    "All retries exhausted for %s",
                    table
                )

                raise

            wait_seconds = attempt * 2

            logger.info(
                "Retrying %s in %s seconds",
                table,
                wait_seconds
            )

            time.sleep(wait_seconds)
def main():
    source_engine = get_source_engine()
    warehouse_engine = get_warehouse_engine()

    try:
        for table, config in TABLE_CONFIG.items():
            load_table(
                source_engine,
                warehouse_engine,
                table,
                config
            )

        logger.info("All seven staging tables loaded successfully!")

    finally:
        source_engine.dispose()
        warehouse_engine.dispose()


if __name__ == "__main__":
    main()
