-- demand pattern by hour of day
-- uses a window function to compute each hour's share of total daily trips
-- and rank hours from busiest to quietest

USE DATABASE TAXI_DB;

SELECT
    pickup_hour,
    COUNT(*)                                                                    AS trips,
    ROUND(AVG(fare_amount), 2)                                                  AS avg_fare,
    -- share of total trips this hour represents
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)                          AS pct_of_total,
    -- rank by trip volume (1 = busiest hour)
    RANK() OVER (ORDER BY COUNT(*) DESC)                                        AS busy_rank
FROM gold.fact_trips
GROUP BY pickup_hour
ORDER BY pickup_hour;
