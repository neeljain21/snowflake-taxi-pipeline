-- bronze layer: raw landing tables, types match the source files exactly
-- no cleaning here, this is the as-is snapshot

USE DATABASE TAXI_DB;
USE SCHEMA BRONZE;

CREATE OR REPLACE TABLE bronze.taxi_trips_raw (
    VendorID                INTEGER,
    tpep_pickup_datetime    TIMESTAMP_NTZ,
    tpep_dropoff_datetime   TIMESTAMP_NTZ,
    passenger_count         FLOAT,
    trip_distance           FLOAT,
    RatecodeID              FLOAT,
    store_and_fwd_flag      VARCHAR(1),
    PULocationID            INTEGER,
    DOLocationID            INTEGER,
    payment_type            INTEGER,
    fare_amount             FLOAT,
    extra                   FLOAT,
    mta_tax                 FLOAT,
    tip_amount              FLOAT,
    tolls_amount            FLOAT,
    improvement_surcharge   FLOAT,
    total_amount            FLOAT,
    congestion_surcharge    FLOAT,
    airport_fee             FLOAT
);

CREATE OR REPLACE TABLE bronze.taxi_zones_raw (
    location_id     INTEGER,
    borough         VARCHAR(50),
    zone            VARCHAR(100),
    service_zone    VARCHAR(50)
);
