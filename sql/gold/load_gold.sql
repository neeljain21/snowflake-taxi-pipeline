-- gold load: build the star schema from silver
-- dims are small lookups, fact is the trip grain

USE DATABASE TAXI_DB;
USE SCHEMA GOLD;

-- date dim: one row per distinct pickup date in silver
TRUNCATE TABLE gold.dim_date;

INSERT INTO gold.dim_date (
    date_key, full_date, year, quarter, month, month_name,
    day, day_of_week, day_name, is_weekend
)
SELECT DISTINCT
    TO_NUMBER(TO_CHAR(pickup_datetime, 'YYYYMMDD'))     AS date_key,
    DATE(pickup_datetime)                                AS full_date,
    YEAR(pickup_datetime)                                AS year,
    QUARTER(pickup_datetime)                             AS quarter,
    MONTH(pickup_datetime)                               AS month,
    MONTHNAME(pickup_datetime)                           AS month_name,
    DAY(pickup_datetime)                                 AS day,
    DAYOFWEEK(pickup_datetime)                           AS day_of_week,
    DAYNAME(pickup_datetime)                             AS day_name,
    -- DAYNAME returns 'Sat'/'Sun' regardless of account WEEK_START setting,
    -- whereas DAYOFWEEK numbering varies (0=Sun by default vs 7=Sun in ISO mode)
    DAYNAME(pickup_datetime) IN ('Sat', 'Sun')           AS is_weekend
FROM silver.trips;

-- zone dim — straight from silver.zones
TRUNCATE TABLE gold.dim_zone;

INSERT INTO gold.dim_zone (zone_id, zone_name, borough, service_zone)
SELECT location_id, zone_name, borough, service_zone
FROM silver.zones;

-- payment dim — distinct values from silver
TRUNCATE TABLE gold.dim_payment;

INSERT INTO gold.dim_payment (payment_id, payment_name)
SELECT DISTINCT payment_type_id, payment_name
FROM silver.trips;

-- vendor dim — distinct values from silver
TRUNCATE TABLE gold.dim_vendor;

INSERT INTO gold.dim_vendor (vendor_id, vendor_name)
SELECT DISTINCT vendor_id, vendor_name
FROM silver.trips;

-- fact: one row per trip, FKs to all four dims
TRUNCATE TABLE gold.fact_trips;

INSERT INTO gold.fact_trips (
    pickup_date_key, pickup_hour,
    pickup_zone_id, dropoff_zone_id,
    vendor_id, payment_id,
    passenger_count, trip_distance, trip_duration_minutes,
    fare_amount, tip_amount, tolls_amount, total_amount
)
SELECT
    TO_NUMBER(TO_CHAR(pickup_datetime, 'YYYYMMDD'))     AS pickup_date_key,
    HOUR(pickup_datetime)                                AS pickup_hour,
    pickup_location_id,
    dropoff_location_id,
    vendor_id,
    payment_type_id,
    passenger_count,
    trip_distance,
    trip_duration_minutes,
    fare_amount,
    tip_amount,
    tolls_amount,
    total_amount
FROM silver.trips;
