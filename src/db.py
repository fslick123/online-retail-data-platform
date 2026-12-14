from sqlalchemy import create_engine
from sqlalchemy.engine import URL

from config import SOURCE_DB, WAREHOUSE_DB

def create_database_engine(credentials, ssl=False):

    url = URL.create(
        drivername="postgresql+psycopg2",
        username=credentials["user"],
        password=credentials["password"],
        host=credentials["host"],
        port=int(credentials["port"]),
        database=credentials["database"]
    )

    options = {}

    if ssl:
        options["connect_args"] = {
            "sslmode": "require"
        }

    return create_engine(
        url,
        pool_pre_ping=True,
        **options
    )


def get_source_engine():

    return create_database_engine(
        SOURCE_DB,
        ssl=True
    )


def get_warehouse_engine():

    return create_database_engine(
        WAREHOUSE_DB
    )