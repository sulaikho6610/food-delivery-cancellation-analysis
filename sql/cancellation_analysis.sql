-- =================================================================
-- Food Delivery Order Cancellation Analysis
-- =================================================================

-- 1. ภาพรวมตัวชี้วัดหลัก (Overall KPI Summary)
SELECT
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(
        100.0 * SUM(CASE WHEN order_status = 'CANCELLED' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS cancellation_rate_pct,
    SUM(CASE WHEN order_status = 'CANCELLED' THEN order_value ELSE 0 END) AS lost_gmv
FROM sample_orders;


-- 2. ค้นหาจุดผิดปกติตามเขตและช่วงเวลา (Anomaly Detection: District & Hour vs Baseline)
WITH baseline AS (
    SELECT
        100.0 * SUM(CASE WHEN order_status = 'CANCELLED' THEN 1 ELSE 0 END) / COUNT(*) AS avg_cancel_rate
    FROM sample_orders
),
district_hour_stats AS (
    SELECT
        district,
        order_hour,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN order_status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_orders,
        ROUND(
            100.0 * SUM(CASE WHEN order_status = 'CANCELLED' THEN 1 ELSE 0 END) / COUNT(*),
            2
        ) AS cancel_rate_pct,
        SUM(CASE WHEN order_status = 'CANCELLED' THEN order_value ELSE 0 END) AS lost_gmv
    FROM sample_orders
    GROUP BY district, order_hour
)
SELECT
    d.district,
    d.order_hour,
    d.total_orders,
    d.cancelled_orders,
    d.cancel_rate_pct,
    ROUND(b.avg_cancel_rate, 2) AS baseline_rate_pct,
    ROUND(d.cancel_rate_pct - b.avg_cancel_rate, 2) AS diff_from_baseline,
    CASE
        WHEN d.cancel_rate_pct > b.avg_cancel_rate + 15 THEN 'HIGH_ANOMALY'
        WHEN d.cancel_rate_pct > b.avg_cancel_rate THEN 'ABOVE_AVERAGE'
        ELSE 'NORMAL'
    END AS status_flag,
    d.lost_gmv
FROM district_hour_stats d
CROSS JOIN baseline b
ORDER BY d.cancel_rate_pct DESC, d.cancelled_orders DESC;


-- 3. แยกสาเหตุการยกเลิก (Root Cause Breakdown)
SELECT
    cancellation_reason,
    COUNT(*) AS cancelled_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct,
    SUM(order_value) AS lost_gmv
FROM sample_orders
WHERE order_status = 'CANCELLED'
GROUP BY cancellation_reason
ORDER BY cancelled_count DESC;


-- 4. วิเคราะห์ผลกระทบจากสภาพอากาศต่อสาเหตุ NO_RIDER (Weather Impact Analysis)
SELECT
    weather_condition,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN cancellation_reason = 'NO_RIDER' THEN 1 ELSE 0 END) AS no_rider_cancels,
    ROUND(
        100.0 * SUM(CASE WHEN cancellation_reason = 'NO_RIDER' THEN 1 ELSE 0 END) / COUNT(*),
        2
    ) AS no_rider_rate_pct
FROM sample_orders
GROUP BY weather_condition
ORDER BY no_rider_rate_pct DESC;
