-- one Snowflake Task example — schedules a daily refresh of the gold layer
-- kept it simple on purpose: a single task that re-runs load_gold logic
-- once a day. you'd normally chain bronze -> silver -> gold tasks together
-- in a real pipeline, but the pattern is the same.

USE DATABASE TAXI_DB;
USE SCHEMA GOLD;

CREATE OR REPLACE TASK gold.refresh_fact_trips
    WAREHOUSE = TAXI_WH
    SCHEDULE  = 'USING CRON 0 6 * * * UTC'   -- every day at 06:00 UTC
AS
    INSERT OVERWRITE INTO gold.fact_trips (
        pickup_date_key, pickup_hour,
        pickup_zone_id, dropoff_zone_id,
        vendor_id, payment_id,
        passenger_count, trip_distance, trip_duration_minutes,
        fare_amount, tip_amount, tolls_amount, total_amount
    )
    SELECT
        TO_NUMBER(TO_CHAR(pickup_datetime, 'YYYYMMDD')),
        HOUR(pickup_datetime),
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

-- tasks are created in a SUSPENDED state, so resume it to enable the schedule
ALTER TASK gold.refresh_fact_trips RESUME;

-- to manually trigger one run (handy for testing): EXECUTE TASK gold.refresh_fact_trips;
-- to disable:                                       ALTER TASK gold.refresh_fact_trips SUSPEND;
