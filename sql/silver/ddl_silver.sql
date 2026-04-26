-- silver layer: cleaned and standardized
-- same grain as bronze (one row per trip) but with the junk filtered out
-- and lookup codes turned into readable strings

USE DATABASE TAXI_DB;
USE SCHEMA SILVER;

CREATE OR REPLACE TABLE silver.trips (
    trip_id                 NUMBER AUTOINCREMENT,
    pickup_datetime         TIMESTAMP_NTZ,
    dropoff_datetime        TIMESTAMP_NTZ,
    pickup_location_id      INTEGER,
    dropoff_location_id     INTEGER,
    vendor_id               INTEGER,
    vendor_name             VARCHAR(50),
    payment_type_id         INTEGER,
    payment_name            VARCHAR(30),
    rate_code_id            INTEGER,
    rate_code_name          VARCHAR(50),
    passenger_count         INTEGER,
    trip_distance           FLOAT,
    trip_duration_minutes   FLOAT,
    fare_amount             FLOAT,
    tip_amount              FLOAT,
    tolls_amount            FLOAT,
    total_amount            FLOAT
);

CREATE OR REPLACE TABLE silver.zones (
    location_id     INTEGER,
    borough         VARCHAR(50),
    zone_name       VARCHAR(100),
    service_zone    VARCHAR(50)
);
