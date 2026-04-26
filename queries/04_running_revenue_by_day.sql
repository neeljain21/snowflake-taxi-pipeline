-- daily revenue with a running total across the month
-- and a 7-day rolling average to smooth out the weekly pattern

USE DATABASE TAXI_DB;

WITH daily AS (
    SELECT
        d.full_date,
        d.day_name,
        COUNT(*)                          AS trips,
        ROUND(SUM(f.total_amount), 2)     AS daily_revenue
    FROM gold.fact_trips f
    JOIN gold.dim_date d ON f.pickup_date_key = d.date_key
    GROUP BY d.full_date, d.day_name
)
SELECT
    full_date,
    day_name,
    trips,
    daily_revenue,
    -- running total from the start of the month
    SUM(daily_revenue) OVER (ORDER BY full_date) AS running_revenue,
    -- 7-day rolling average — smooths out weekday/weekend swing
    ROUND(
        AVG(daily_revenue) OVER (
            ORDER BY full_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS rolling_7day_avg
FROM daily
ORDER BY full_date;
