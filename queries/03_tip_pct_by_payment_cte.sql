-- tip behavior by payment method
-- using a CTE to compute per-trip tip percentage first,
-- then aggregate by payment type

USE DATABASE TAXI_DB;

WITH trip_tips AS (
    SELECT
        p.payment_name,
        f.fare_amount,
        f.tip_amount,
        -- tip as a percentage of fare (not total — total includes tolls/surcharges)
        CASE
            WHEN f.fare_amount > 0 THEN 100.0 * f.tip_amount / f.fare_amount
            ELSE 0
        END AS tip_pct
    FROM gold.fact_trips f
    JOIN gold.dim_payment p ON f.payment_id = p.payment_id
)
SELECT
    payment_name,
    COUNT(*)                          AS trips,
    ROUND(AVG(fare_amount), 2)        AS avg_fare,
    ROUND(AVG(tip_amount), 2)         AS avg_tip,
    ROUND(AVG(tip_pct), 2)            AS avg_tip_pct,
    -- cash trips usually log $0 tips (drivers pocket cash tips), so we expect this to be near zero
    ROUND(SUM(CASE WHEN tip_amount = 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pct_zero_tip
FROM trip_tips
GROUP BY payment_name
ORDER BY trips DESC;
