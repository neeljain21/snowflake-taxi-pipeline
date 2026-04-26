-- gold layer: star schema for analytics
-- one fact table at the trip grain, four small dimensions around it

USE DATABASE TAXI_DB;
USE SCHEMA GOLD;

CREATE OR REPLACE TABLE gold.dim_date (
    date_key        INTEGER PRIMARY KEY,   -- yyyymmdd
    full_date       DATE,
    year            INTEGER,
    quarter         INTEGER,
    month           INTEGER,
    month_name      VARCHAR(12),
    day             INTEGER,
    day_of_week     INTEGER,
    day_name        VARCHAR(12),
    is_weekend      BOOLEAN
);

CREATE OR REPLACE TABLE gold.dim_zone (
    zone_id         INTEGER PRIMARY KEY,
    zone_name       VARCHAR(100),
    borough         VARCHAR(50),
    service_zone    VARCHAR(50)
);

CREATE OR REPLACE TABLE gold.dim_payment (
    payment_id      INTEGER PRIMARY KEY,
    payment_name    VARCHAR(30)
);

CREATE OR REPLACE TABLE gold.dim_vendor (
    vendor_id       INTEGER PRIMARY KEY,
    vendor_name     VARCHAR(50)
);

CREATE OR REPLACE TABLE gold.fact_trips (
    trip_key                NUMBER AUTOINCREMENT PRIMARY KEY,
    pickup_date_key         INTEGER,
    pickup_hour             INTEGER,
    pickup_zone_id          INTEGER,
    dropoff_zone_id         INTEGER,
    vendor_id               INTEGER,
    payment_id              INTEGER,
    passenger_count         INTEGER,
    trip_distance           FLOAT,
    trip_duration_minutes   FLOAT,
    fare_amount             FLOAT,
    tip_amount              FLOAT,
    tolls_amount            FLOAT,
    total_amount            FLOAT
);
