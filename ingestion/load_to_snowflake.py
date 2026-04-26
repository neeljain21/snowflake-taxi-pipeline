"""Uploads the raw parquet + CSV to a Snowflake internal stage and runs
COPY INTO to populate the bronze tables.

Two ingestion paths here on purpose — parquet for the big trip file, CSV for
the zone lookup. Same PUT/COPY pattern, different file format.
"""

import os
import sys
import time
from dotenv import load_dotenv
import snowflake.connector

load_dotenv()

DATA_DIR = os.path.join(os.path.dirname(__file__), "..", "data")
TRIP_FILE = "yellow_tripdata_2023-01.parquet"
ZONE_FILE = "taxi_zone_lookup.csv"


def get_conn():
    return snowflake.connector.connect(
        user=os.environ["SNOWFLAKE_USER"],
        password=os.environ["SNOWFLAKE_PASSWORD"],
        account=os.environ["SNOWFLAKE_ACCOUNT"],
        warehouse=os.environ["SNOWFLAKE_WAREHOUSE"],
        database=os.environ["SNOWFLAKE_DATABASE"],
        role=os.environ.get("SNOWFLAKE_ROLE", "ACCOUNTADMIN"),
    )


def put_file(cur, local_path: str, stage: str):
    # forward slashes work on windows for the PUT command
    abs_path = local_path.replace("\\", "/")
    print(f"  PUT {os.path.basename(local_path)} -> {stage}")
    cur.execute(f"PUT 'file://{abs_path}' {stage} OVERWRITE = TRUE AUTO_COMPRESS = FALSE")


def copy_into(cur, table: str, stage: str, file_name: str, file_format: str,
              match_by_name: bool = False):
    # parquet needs MATCH_BY_COLUMN_NAME so snowflake knows which parquet field
    # goes into which table column. csv is positional — no match clause needed.
    match_clause = "MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE" if match_by_name else ""

    print(f"  COPY INTO {table} from {file_name}")
    sql = f"""
        COPY INTO {table}
        FROM {stage}
        FILES = ('{file_name}')
        FILE_FORMAT = (FORMAT_NAME = {file_format})
        {match_clause}
        ON_ERROR = 'ABORT_STATEMENT'
    """
    cur.execute(sql)
    rows = cur.fetchall()
    # COPY result columns: file, status, rows_parsed, rows_loaded, ...
    for r in rows:
        print(f"    {r[0]}: status={r[1]}, rows_loaded={r[3]}")


def main():
    trip_path = os.path.join(DATA_DIR, TRIP_FILE)
    zone_path = os.path.join(DATA_DIR, ZONE_FILE)

    if not os.path.exists(trip_path) or not os.path.exists(zone_path):
        print("source files missing — run ingestion/download_data.py first")
        sys.exit(1)

    conn = get_conn()
    cur = conn.cursor()

    try:
        cur.execute("USE SCHEMA BRONZE")

        print("loading parquet trip data...")
        t0 = time.time()
        cur.execute("TRUNCATE TABLE IF EXISTS bronze.taxi_trips_raw")
        put_file(cur, trip_path, "@bronze.taxi_stage")
        copy_into(
            cur,
            "bronze.taxi_trips_raw",
            "@bronze.taxi_stage",
            TRIP_FILE,
            "bronze.parquet_format",
            match_by_name=True,
        )
        print(f"  done in {time.time() - t0:.1f}s")

        print("loading csv zone lookup...")
        t0 = time.time()
        cur.execute("TRUNCATE TABLE IF EXISTS bronze.taxi_zones_raw")
        put_file(cur, zone_path, "@bronze.taxi_stage")
        copy_into(
            cur,
            "bronze.taxi_zones_raw",
            "@bronze.taxi_stage",
            ZONE_FILE,
            "bronze.csv_format",
        )
        print(f"  done in {time.time() - t0:.1f}s")

        cur.execute("SELECT COUNT(*) FROM bronze.taxi_trips_raw")
        trips = cur.fetchone()[0]
        cur.execute("SELECT COUNT(*) FROM bronze.taxi_zones_raw")
        zones = cur.fetchone()[0]
        print(f"\nbronze counts — trips: {trips:,}  zones: {zones}")

    finally:
        cur.close()
        conn.close()


if __name__ == "__main__":
    main()
