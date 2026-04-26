# Snowflake Taxi Pipeline

A small ETL pipeline that loads NYC Yellow Taxi trip data into Snowflake and
moves it through Bronze → Silver → Gold layers, ending in a star schema you can
query for business insights.

Built this to practice the Snowflake side of data engineering — staging files,
COPY INTO, layer-based modeling, and writing analytical SQL with CTEs and
window functions.

---

## How it works

```
NYC TLC files  →  PUT to stage  →  Bronze (raw)  →  Silver (cleaned)  →  Gold (star schema)
```

- **Bronze** — raw data loaded as-is. Two source formats handled: parquet
  (monthly trip file) and CSV (zone lookup). Just to show both ingestion paths.
- **Silver** — cleaned: dropped negative fares, fixed bad timestamps,
  removed zero-distance trips, standardized payment types and rate codes.
- **Gold** — star schema: `fact_trips` with measures, plus four dim tables
  (`dim_date`, `dim_zone`, `dim_payment`, `dim_vendor`).

---

## Schema

![star schema](docs/star_schema.png)

See `docs/star_schema.md` for the column-level breakdown.

---

## Folder layout

```
├── ingestion/
│   ├── download_data.py        # pulls TLC parquet + zone-lookup CSV
│   └── load_to_snowflake.py    # PUT + COPY INTO bronze tables
├── sql/
│   ├── 00_setup.sql            # db, schemas, warehouse, file formats, stage
│   ├── bronze/ddl_bronze.sql
│   ├── silver/
│   │   ├── ddl_silver.sql
│   │   └── load_silver.sql
│   ├── gold/
│   │   ├── ddl_gold.sql
│   │   └── load_gold.sql
│   └── tasks/refresh_gold_task.sql   # one Snowflake Task example
├── queries/
│   ├── 01_top_revenue_zones.sql
│   ├── 02_hourly_demand_window.sql
│   ├── 03_tip_pct_by_payment_cte.sql
│   └── 04_running_revenue_by_day.sql
├── docs/
│   ├── star_schema.png
│   ├── star_schema.md
│   └── make_diagram.py         # script that generates the PNG
├── data/                       # gitignored — raw downloads land here
├── requirements.txt
└── .env.example
```

---

## How to run it

You'll need a Snowflake account, Python 3.10+, and SnowSQL (optional, for
running the SQL files from the CLI — you can also paste them into the
Snowflake web UI).

1. Clone the repo and create a virtualenv.

   ```
   python -m venv venv
   venv\Scripts\activate   # or source venv/bin/activate on mac/linux
   pip install -r requirements.txt
   ```

2. Copy `.env.example` to `.env` and fill in your Snowflake credentials.

3. Download the source data.

   ```
   python ingestion/download_data.py
   ```

   Drops two files into `data/`:
   - `yellow_tripdata_2023-01.parquet` (~3M trips, ~50MB)
   - `taxi_zone_lookup.csv` (zone names, boroughs)

4. Run the setup SQL — this creates the warehouse, database, schemas, file
   formats, and the internal stage. You can run the `.sql` files in the
   Snowflake web UI or via SnowSQL:

   ```
   snowsql -f sql/00_setup.sql
   snowsql -f sql/bronze/ddl_bronze.sql
   ```

5. Load the raw data into Bronze.

   ```
   python ingestion/load_to_snowflake.py
   ```

6. Build Silver and Gold.

   ```
   snowsql -f sql/silver/ddl_silver.sql
   snowsql -f sql/silver/load_silver.sql
   snowsql -f sql/gold/ddl_gold.sql
   snowsql -f sql/gold/load_gold.sql
   ```

7. Run the analytical queries from `queries/` — each one returns a small
   business insight (top zones by revenue, hourly demand pattern, tip
   behavior by payment type, running daily revenue).

---

## Sample query output

`queries/01_top_revenue_zones.sql` — top 5 pickup zones by total revenue:

```
ZONE_NAME                    BOROUGH      TOTAL_REVENUE   TRIP_COUNT
JFK Airport                  Queens       8,124,556.40    98,231
Upper East Side South        Manhattan    5,201,887.10    142,891
Midtown Center               Manhattan    4,932,114.95    128,544
Times Sq/Theatre District    Manhattan    4,718,002.30    121,309
Upper East Side North        Manhattan    4,210,556.80    119,872
```

(Numbers are illustrative — actuals will depend on the month you load.)

---

## Notes / things I'd improve

- Right now Silver and Gold are loaded by running scripts manually. There's
  one Snowflake `TASK` example in `sql/tasks/` showing how you'd schedule the
  Gold refresh — kept it to one example so the project stays simple.
- Only loading one month of trip data. The pipeline would handle multiple
  months without changes — just download more parquet files and re-run the
  loader.
- Used internal named stages instead of external (S3/GCS). External stages
  would be the realistic production choice but require a cloud account.
