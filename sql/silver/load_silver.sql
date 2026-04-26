-- silver load: clean bronze and write into silver tables
-- run after bronze has been populated

USE DATABASE TAXI_DB;
USE SCHEMA SILVER;

TRUNCATE TABLE silver.trips;

INSERT INTO silver.trips (
    pickup_datetime, dropoff_datetime,
    pickup_location_id, dropoff_location_id,
    vendor_id, vendor_name,
    payment_type_id, payment_name,
    rate_code_id, rate_code_name,
    passenger_count, trip_distance, trip_duration_minutes,
    fare_amount, tip_amount, tolls_amount, total_amount
)
SELECT
    tpep_pickup_datetime,
    tpep_dropoff_datetime,
    PULocationID,
    DOLocationID,
    VendorID,
    -- TLC vendor codes: 1 = Creative Mobile, 2 = Curb (formerly VeriFone)
    CASE VendorID
        WHEN 1 THEN 'Creative Mobile Technologies'
        WHEN 2 THEN 'Curb Mobility'
        ELSE 'Unknown'
    END AS vendor_name,
    payment_type,
    CASE payment_type
        WHEN 1 THEN 'Credit Card'
        WHEN 2 THEN 'Cash'
        WHEN 3 THEN 'No Charge'
        WHEN 4 THEN 'Dispute'
        WHEN 5 THEN 'Unknown'
        WHEN 6 THEN 'Voided Trip'
        ELSE 'Unknown'
    END AS payment_name,
    RatecodeID::INTEGER,
    CASE RatecodeID::INTEGER
        WHEN 1 THEN 'Standard'
        WHEN 2 THEN 'JFK'
        WHEN 3 THEN 'Newark'
        WHEN 4 THEN 'Nassau/Westchester'
        WHEN 5 THEN 'Negotiated'
        WHEN 6 THEN 'Group Ride'
        ELSE 'Unknown'
    END AS rate_code_name,
    passenger_count::INTEGER,
    trip_distance,
    DATEDIFF('minute', tpep_pickup_datetime, tpep_dropoff_datetime) AS trip_duration_minutes,
    fare_amount,
    tip_amount,
    tolls_amount,
    total_amount
FROM bronze.taxi_trips_raw
WHERE tpep_pickup_datetime IS NOT NULL
  AND tpep_dropoff_datetime IS NOT NULL
  -- drop trips with bad timestamps (dropoff before pickup, or trips outside Jan 2023)
  AND tpep_dropoff_datetime > tpep_pickup_datetime
  AND tpep_pickup_datetime >= '2023-01-01'
  AND tpep_pickup_datetime <  '2023-02-01'
  -- drop zero-distance and negative-distance trips
  AND trip_distance > 0
  -- drop refunds and obvious data errors
  AND fare_amount > 0
  AND total_amount > 0
  -- cap at something reasonable to remove outliers
  AND trip_distance < 100;

TRUNCATE TABLE silver.zones;

INSERT INTO silver.zones (location_id, borough, zone_name, service_zone)
SELECT location_id, borough, zone, service_zone
FROM bronze.taxi_zones_raw;
