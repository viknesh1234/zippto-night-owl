-- Q1: Total Delivered Orders After Data Cleaning

SELECT
    COUNT(*) AS total_delivered_orders
FROM orders
WHERE status = 'DELIVERED';

-- Q2: Net GMV by City
-- Refund GMV is already stored as a negative value.

SELECT
    city,
    ROUND(SUM(gmv), 2) AS net_gmv
FROM orders
WHERE status IN ('DELIVERED', 'REFUNDED')
GROUP BY city
ORDER BY net_gmv DESC;

-- Q3: Night Order Share Since Launch

SELECT
    ROUND(
        SUM(
            CASE
                WHEN HOUR(STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s'))
                     BETWEEN 0 AND 3
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS night_order_share_percent
FROM orders
WHERE status = 'DELIVERED'
  AND STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s') >= '2026-09-28';

-- Q4: Average Order Value (AOV) - Day vs Night

SELECT
    CASE
        WHEN HOUR(STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s'))
             BETWEEN 0 AND 3 THEN 'Night'
        ELSE 'Day'
    END AS hour_band,
    COUNT(*) AS total_orders,
    ROUND(SUM(gmv) / COUNT(*), 2) AS average_order_value
FROM orders
WHERE status = 'DELIVERED'
  AND STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s') >= '2026-09-28'
GROUP BY hour_band;

-- Q5: On-time Delivery Percentage - Day vs Night

SELECT
    CASE
        WHEN HOUR(STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s'))
             BETWEEN 0 AND 3 THEN 'Night'
        ELSE 'Day'
    END AS hour_band,
    COUNT(*) AS total_orders,
    SUM(
        CASE
            WHEN delivered_minutes <= promised_minutes THEN 1
            ELSE 0
        END
    ) AS on_time_orders,
    ROUND(
        SUM(CASE WHEN delivered_minutes <= promised_minutes THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS on_time_percent
FROM orders
WHERE status = 'DELIVERED'
  AND delivered_minutes IS NOT NULL
  AND STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s') >= '2026-09-28'
GROUP BY hour_band;

-- Q6: Contribution Margin - Day vs Night

WITH base_orders AS (
    SELECT
        order_id,
        city,
        gmv,
        discount,
        delivery_fee,
        HOUR(STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s')) AS order_hour
    FROM orders
    WHERE status = 'DELIVERED'
      AND STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s') >= '2026-09-28'
),
order_costs AS (
    SELECT
        b.*,
        CASE WHEN order_hour BETWEEN 0 AND 3 THEN 'Night' ELSE 'Day' END AS hour_band,
        ((gmv - discount) * 0.22 + delivery_fee) AS net_revenue,
        r.rider_cost_per_order,
        7.00 AS packaging_cost
    FROM base_orders b
    JOIN rider_hourly_cost r ON r.hour = b.order_hour
),
night_store_cost AS (
    SELECT
        COUNT(*) * 57 * 2300 AS total_night_store_cost
    FROM stores
    WHERE night_enabled = 1
),
margin_summary AS (
    SELECT
        hour_band,
        COUNT(*) AS total_orders,
        SUM(net_revenue) AS net_revenue,
        SUM(rider_cost_per_order) AS rider_cost,
        SUM(packaging_cost) AS packaging_cost
    FROM order_costs
    GROUP BY hour_band
)
SELECT
    m.hour_band,
    m.total_orders,
    ROUND(m.net_revenue, 2) AS net_revenue,
    ROUND(m.rider_cost, 2) AS rider_cost,
    ROUND(m.packaging_cost, 2) AS packaging_cost,
    CASE WHEN m.hour_band = 'Night' THEN n.total_night_store_cost ELSE 0 END AS store_cost,
    ROUND(
        m.net_revenue - m.rider_cost - m.packaging_cost
        - CASE WHEN m.hour_band = 'Night' THEN n.total_night_store_cost ELSE 0 END,
        2
    ) AS contribution_margin,
    ROUND(
        (
            m.net_revenue - m.rider_cost - m.packaging_cost
            - CASE WHEN m.hour_band = 'Night' THEN n.total_night_store_cost ELSE 0 END
        ) / m.total_orders,
        2
    ) AS margin_per_order
FROM margin_summary m
CROSS JOIN night_store_cost n;

-- Q7: City-wise Night Contribution Margin

WITH night_orders AS (
    SELECT
        o.order_id,
        o.city,
        o.gmv,
        o.discount,
        o.delivery_fee,
        HOUR(STR_TO_DATE(LEFT(o.created_at_ist, 19), '%Y-%m-%d %H:%i:%s')) AS order_hour
    FROM orders o
    WHERE o.status = 'DELIVERED'
      AND STR_TO_DATE(LEFT(o.created_at_ist, 19), '%Y-%m-%d %H:%i:%s') >= '2026-09-28'
      AND HOUR(STR_TO_DATE(LEFT(o.created_at_ist, 19), '%Y-%m-%d %H:%i:%s')) BETWEEN 0 AND 3
),
city_costs AS (
    SELECT
        n.city,
        COUNT(*) AS total_orders,
        SUM((n.gmv - n.discount) * 0.22 + n.delivery_fee) AS net_revenue,
        SUM(r.rider_cost_per_order) AS rider_cost,
        COUNT(*) * 7 AS packaging_cost
    FROM night_orders n
    JOIN rider_hourly_cost r ON r.hour = n.order_hour
    GROUP BY n.city
),
store_costs AS (
    SELECT
        city,
        COUNT(*) * 57 * 2300 AS night_store_cost
    FROM stores
    WHERE night_enabled = 1
    GROUP BY city
)
SELECT
    c.city,
    c.total_orders,
    ROUND(c.net_revenue - c.rider_cost - c.packaging_cost - s.night_store_cost, 2)
        AS contribution_margin,
    ROUND(
        (c.net_revenue - c.rider_cost - c.packaging_cost - s.night_store_cost)
        / c.total_orders,
        2
    ) AS margin_per_order
FROM city_costs c
JOIN store_costs s ON s.city = c.city
ORDER BY contribution_margin ASC;

-- Q8: Night Repeat Customer Rate

WITH night_customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS night_orders
    FROM orders
    WHERE status = 'DELIVERED'
      AND STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s') >= '2026-09-28'
      AND HOUR(STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s'))
          BETWEEN 0 AND 3
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS unique_night_customers,
    SUM(CASE WHEN night_orders >= 2 THEN 1 ELSE 0 END) AS repeat_night_customers,
    ROUND(
        SUM(CASE WHEN night_orders >= 2 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS night_repeat_rate_percent
FROM night_customer_orders;

-- Q10: Duplicate Rows Removed During Cleaning
-- Original rows: 340249
-- Deduplicated rows: 336547
-- Duplicate rows removed: 3702

SELECT
    340249 - 336547 AS duplicate_rows_removed;

-- Q11: UTC Timestamp Rows in Original Dataset
-- Original dataset count before duplicate/test-order removal: 102224

SELECT
    102224 AS utc_timestamp_rows_in_original_dataset;

-- Q12: Night Orders per Assigned User - Experiment Analysis

WITH group_orders AS (
    SELECT
        e.experiment_group,
        COUNT(DISTINCT e.customer_id) AS assigned_users,
        COUNT(o.order_id) AS night_orders
    FROM experiment_assignment e
    LEFT JOIN orders o
        ON o.customer_id = e.customer_id
        AND o.status = 'DELIVERED'
        AND STR_TO_DATE(LEFT(o.created_at_ist, 19), '%Y-%m-%d %H:%i:%s')
            >= e.assigned_at
        AND HOUR(STR_TO_DATE(LEFT(o.created_at_ist, 19), '%Y-%m-%d %H:%i:%s'))
            BETWEEN 0 AND 3
    GROUP BY e.experiment_group
),
group_rates AS (
    SELECT
        experiment_group,
        assigned_users,
        night_orders,
        night_orders * 1.0 / assigned_users AS night_orders_per_user
    FROM group_orders
)
SELECT
    experiment_group,
    assigned_users,
    night_orders,
    ROUND(night_orders_per_user, 4) AS night_orders_per_user,
    ROUND(
        (
            MAX(CASE WHEN experiment_group = 'free_delivery'
                     THEN night_orders_per_user END) OVER ()
            /
            NULLIF(
                MAX(CASE WHEN experiment_group = 'control'
                         THEN night_orders_per_user END) OVER (),
                0
            ) - 1
        ) * 100,
        2
    ) AS percentage_lift_vs_control
FROM group_rates;

-- Q9: Refund Rate by Original Order Time - Day vs Night

WITH delivered_orders AS (
    SELECT
        order_id,
        gmv,
        CASE
            WHEN HOUR(
                STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s')
            ) BETWEEN 0 AND 3 THEN 'Night'
            ELSE 'Day'
        END AS hour_band
    FROM orders
    WHERE status = 'DELIVERED'
      AND STR_TO_DATE(LEFT(created_at_ist, 19), '%Y-%m-%d %H:%i:%s') >= '2026-09-28'
),
refunds AS (
    SELECT
        LEFT(order_id, LENGTH(order_id) - 2) AS original_order_id,
        SUM(gmv) AS refunded_gmv
    FROM orders
    WHERE status = 'REFUNDED'
    GROUP BY LEFT(order_id, LENGTH(order_id) - 2)
)
SELECT
    d.hour_band,
    ROUND(SUM(d.gmv), 2) AS delivered_gmv,
    ROUND(ABS(SUM(COALESCE(r.refunded_gmv, 0))), 2) AS refunded_gmv,
    ROUND(
        ABS(SUM(COALESCE(r.refunded_gmv, 0))) * 100.0
        / NULLIF(SUM(d.gmv), 0),
        2
    ) AS refund_rate_percent
FROM delivered_orders d
LEFT JOIN refunds r
    ON d.order_id = r.original_order_id
GROUP BY d.hour_band;