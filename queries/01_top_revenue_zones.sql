-- top 10 pickup zones by revenue
-- joins fact_trips to dim_zone to get readable names

USE DATABASE TAXI_DB;

SELECT
    z.zone_name,
    z.borough,
    COUNT(*)                          AS trip_count,
    ROUND(SUM(f.total_amount), 2)     AS total_revenue,
    ROUND(AVG(f.total_amount), 2)     AS avg_fare
FROM gold.fact_trips f
JOIN gold.dim_zone z ON f.pickup_zone_id = z.zone_id
GROUP BY z.zone_name, z.borough
ORDER BY total_revenue DESC
LIMIT 10;
