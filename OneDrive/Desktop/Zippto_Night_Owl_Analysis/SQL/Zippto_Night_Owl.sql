USE zippto_night_owl;
-- STEP 01: DATASET TABLE AUDIT

SHOW TABLES;

-- =====================================================
-- STEP 02: DATASET ROW COUNT AUDIT
-- =====================================================

SELECT 'cleaned_orders' AS table_name,
       COUNT(*) AS total_rows
FROM `zippto_powerbi_data-cleaned_orders`

UNION ALL

SELECT 'customers', COUNT(*)
FROM `zippto_powerbi_data-customers`

UNION ALL

SELECT 'experiment_assignment', COUNT(*)
FROM `zippto_powerbi_data-experiment_assignment`

UNION ALL

SELECT 'rider_hourly_cost', COUNT(*)
FROM `zippto_powerbi_data-rider_hourly_cost`

UNION ALL

SELECT 'riders', COUNT(*)
FROM `zippto_powerbi_data-riders`

UNION ALL

SELECT 'stores', COUNT(*)
FROM `zippto_powerbi_data-stores`;

-- =====================================================
-- STEP 03: DATASET SCHEMA ANALYSIS
-- =====================================================

DESCRIBE `zippto_powerbi_data-cleaned_orders`;

DESCRIBE `zippto_powerbi_data-customers`;

DESCRIBE `zippto_powerbi_data-experiment_assignment`;

DESCRIBE `zippto_powerbi_data-rider_hourly_cost`;

DESCRIBE `zippto_powerbi_data-riders`;

DESCRIBE `zippto_powerbi_data-stores`;

-- =====================================================
-- STEP 04: NULL VALUE AUDIT - ORDERS
-- =====================================================

SELECT
    COUNT(*) AS total_rows,

    SUM(order_id IS NULL) AS missing_order_id,

    SUM(customer_id IS NULL) AS missing_customer_id,

    SUM(store_id IS NULL) AS missing_store_id,

    SUM(rider_id IS NULL) AS missing_rider_id,

    SUM(created_at_ist IS NULL) AS missing_timestamp,

    SUM(city IS NULL) AS missing_city,

    SUM(status IS NULL) AS missing_status,

    SUM(gmv IS NULL) AS missing_gmv,

    SUM(discount IS NULL) AS missing_discount,

    SUM(delivery_fee IS NULL) AS missing_delivery_fee,

    SUM(delivered_minutes IS NULL) AS missing_delivery_minutes,

    SUM(promised_minutes IS NULL) AS missing_promised_minutes

FROM `zippto_powerbi_data-cleaned_orders`;


-- =====================================================
-- STEP 05: DUPLICATE ORDER ID AUDIT
-- =====================================================

-- Total rows and unique order IDs
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_order_ids,
    COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_extra_rows
FROM `zippto_powerbi_data-cleaned_orders`;


-- Identify duplicate order IDs
SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM `zippto_powerbi_data-cleaned_orders`
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- =====================================================
-- STEP 06: ORDER STATUS DISTRIBUTION
-- =====================================================

SELECT
    status,
    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM `zippto_powerbi_data-cleaned_orders`),
        2
    ) AS percentage

FROM `zippto_powerbi_data-cleaned_orders`

GROUP BY status

ORDER BY total_orders DESC;


-- =====================================================
-- STEP 07: CITY-WISE ORDER DISTRIBUTION
-- =====================================================

SELECT
    city,
    COUNT(*) AS total_orders
FROM `zippto_powerbi_data-cleaned_orders`
GROUP BY city
ORDER BY total_orders DESC;


-- =====================================================
-- STEP 08: UTC VS IST TIMESTAMP AUDIT
-- =====================================================

SELECT
    COUNT(*) AS total_rows,

    SUM(source_system = 'legacy_pos') AS legacy_pos_rows,

    SUM(source_system = 'app') AS app_rows,

    SUM(created_at_ist IS NULL) AS missing_ist_timestamps

FROM `zippto_powerbi_data-cleaned_orders`;


-- =====================================================
-- STEP 09: REFUND DATA QUALITY AUDIT
-- =====================================================

SELECT
    COUNT(*) AS total_refund_rows,

    SUM(gmv < 0) AS negative_gmv_refunds,

    SUM(gmv >= 0) AS non_negative_gmv_refunds,

    ROUND(SUM(gmv), 2) AS total_refund_gmv,

    SUM(order_id IS NULL) AS missing_order_ids

FROM `zippto_powerbi_data-cleaned_orders`

WHERE status = 'REFUNDED';

-- =====================================================
-- STEP 10: TEST ORDER AUDIT
-- =====================================================

SELECT
    COUNT(*) AS total_rows,

    SUM(is_test = 1) AS test_orders,

    SUM(is_test = 0) AS non_test_orders,

    SUM(is_test IS NULL) AS missing_test_flag

FROM `zippto_powerbi_data-cleaned_orders`;

-- =====================================================
-- STEP 11: FOREIGN KEY VALIDATION
-- =====================================================

SELECT
    COUNT(*) AS total_orders,

    SUM(c.customer_id IS NULL) AS invalid_customer_ids,

    SUM(s.store_id IS NULL) AS invalid_store_ids,

    SUM(r.rider_id IS NULL) AS invalid_rider_ids

FROM `zippto_powerbi_data-cleaned_orders` o

LEFT JOIN `zippto_powerbi_data-customers` c
    ON o.customer_id = c.customer_id

LEFT JOIN `zippto_powerbi_data-stores` s
    ON o.store_id = s.store_id

LEFT JOIN `zippto_powerbi_data-riders` r
    ON o.rider_id = r.rider_id;
    

-- =====================================================
-- STEP 12: TOTAL DELIVERED ORDERS
-- =====================================================

SELECT
    COUNT(DISTINCT order_id) AS total_delivered_orders,

    COUNT(DISTINCT customer_id) AS unique_customers,

    COUNT(DISTINCT store_id) AS active_stores,

    MIN(created_at_ist) AS first_order_date,

    MAX(created_at_ist) AS last_order_date

FROM `zippto_powerbi_data-cleaned_orders`

WHERE status = 'DELIVERED';


-- =====================================================
-- STEP 13: CITY-WISE NET GMV ANALYSIS
-- QUESTION 02
-- =====================================================

SELECT
    city,

    ROUND(
        SUM(gmv),
        2
    ) AS net_gmv,

    RANK() OVER (
        ORDER BY SUM(gmv) DESC
    ) AS city_rank

FROM `zippto_powerbi_data-cleaned_orders`

WHERE created_at_ist >= '2026-09-28 00:00:00'

GROUP BY city

ORDER BY net_gmv DESC;


-- =====================================================
-- STEP 14: NIGHT VS DAY ORDER SHARE
-- QUESTION 03
-- =====================================================

SELECT
    hour_band,
    total_orders,

    ROUND(
        total_orders * 100.0 /
        SUM(total_orders) OVER (),
        2
    ) AS order_percentage

FROM (
    SELECT
        CASE
            WHEN HOUR(created_at_ist) BETWEEN 0 AND 3
            THEN 'Night'
            ELSE 'Day'
        END AS hour_band,

        COUNT(*) AS total_orders

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE created_at_ist >= '2026-09-28 00:00:00'
      AND status <> 'REFUNDED'

    GROUP BY
        CASE
            WHEN HOUR(created_at_ist) BETWEEN 0 AND 3
            THEN 'Night'
            ELSE 'Day'
        END
) AS order_summary

ORDER BY order_percentage DESC;

-- =====================================================
-- STEP 15: NIGHT VS DAY AOV ANALYSIS
-- QUESTION 04
-- =====================================================

SELECT
    CASE
        WHEN HOUR(created_at_ist) BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS hour_band,

    COUNT(DISTINCT order_id) AS delivered_orders,

    ROUND(SUM(gmv), 2) AS total_gmv,

    ROUND(
        SUM(gmv) / COUNT(DISTINCT order_id),
        2
    ) AS average_order_value

FROM `zippto_powerbi_data-cleaned_orders`

WHERE created_at_ist >= '2026-09-28 00:00:00'
  AND status = 'DELIVERED'

GROUP BY
    CASE
        WHEN HOUR(created_at_ist) BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END

ORDER BY average_order_value DESC;


-- =====================================================
-- STEP 16: ON-TIME DELIVERY ANALYSIS
-- QUESTION 05
-- =====================================================

SELECT
    CASE
        WHEN HOUR(created_at_ist) BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS hour_band,

    COUNT(*) AS delivered_orders,

    SUM(
        CASE
            WHEN delivered_minutes <= promised_minutes
            THEN 1
            ELSE 0
        END
    ) AS on_time_orders,

    ROUND(
        SUM(
            CASE
                WHEN delivered_minutes <= promised_minutes
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS on_time_percentage

FROM `zippto_powerbi_data-cleaned_orders`

WHERE created_at_ist >= '2026-09-28 00:00:00'
  AND status = 'DELIVERED'

GROUP BY
    CASE
        WHEN HOUR(created_at_ist) BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END

ORDER BY on_time_percentage DESC;    


-- =====================================================
-- STEP 18: VARIABLE CONTRIBUTION ANALYSIS
-- QUESTION 06
-- =====================================================

SELECT
    o.hour_band,

    COUNT(*) AS delivered_orders,

    ROUND(
        SUM(0.22 * (o.gmv - o.discount) + o.delivery_fee),
        2
    ) AS net_revenue,

    ROUND(
        SUM(r.rider_cost_per_order),
        2
    ) AS total_rider_cost,

    ROUND(
        COUNT(*) * 7,
        2
    ) AS packaging_cost,

    ROUND(
        SUM(0.22 * (o.gmv - o.discount) + o.delivery_fee)
        - SUM(r.rider_cost_per_order)
        - COUNT(*) * 7,
        2
    ) AS variable_contribution,

    ROUND(
        (
            SUM(0.22 * (o.gmv - o.discount) + o.delivery_fee)
            - SUM(r.rider_cost_per_order)
            - COUNT(*) * 7
        ) / COUNT(*),
        2
    ) AS contribution_per_order

FROM `zippto_powerbi_data-cleaned_orders` o

JOIN `zippto_powerbi_data-rider_hourly_cost` r
    ON o.order_hour = r.hour

WHERE o.created_at_ist >= '2026-09-28 00:00:00'
  AND o.status = 'DELIVERED'

GROUP BY o.hour_band

ORDER BY contribution_per_order DESC;

-- =====================================================
-- STEP 20: NIGHT STORE FIXED COST ANALYSIS
-- QUESTION 06
-- =====================================================

SELECT
    city,

    COUNT(*) AS night_enabled_stores,

    COUNT(*) * 2300 AS fixed_cost_per_night,

    COUNT(*) * 2300 * 57 AS total_fixed_cost

FROM `zippto_powerbi_data-stores`

WHERE night_enabled = 1

GROUP BY city

ORDER BY total_fixed_cost DESC;

-- =====================================================
-- STEP 21: REFUND IMPACT ANALYSIS
-- QUESTION 06
-- =====================================================

SELECT
    COUNT(*) AS total_refund_rows,

    COUNT(DISTINCT order_id) AS refunded_orders,

    ROUND(SUM(gmv), 2) AS total_refund_gmv,

    ROUND(ABS(SUM(gmv)) * 0.22, 2)
        AS estimated_gross_margin_impact

FROM `zippto_powerbi_data-cleaned_orders`

WHERE status = 'REFUNDED'
  AND created_at_ist >= '2026-09-28 00:00:00';
  
  -- =====================================================
-- STEP 22A: REFUND TO ORIGINAL ORDER VALIDATION
-- =====================================================

SELECT
    COUNT(*) AS refund_rows,

    COUNT(DISTINCT r.order_id) AS unique_refunded_orders,

    SUM(o.order_id IS NOT NULL) AS matched_original_orders,

    SUM(o.order_id IS NULL) AS unmatched_original_orders

FROM `zippto_powerbi_data-cleaned_orders` r

LEFT JOIN `zippto_powerbi_data-cleaned_orders` o
    ON r.order_id = o.order_id
    AND o.status = 'DELIVERED'

WHERE r.status = 'REFUNDED'
  AND r.created_at_ist >= '2026-09-28 00:00:00';
  
  
  
  -- =====================================================
-- STEP 23: CITY-WISE NIGHT CONTRIBUTION
-- QUESTION 07
-- =====================================================

SELECT
    o.city,

    COUNT(*) AS night_orders,

    ROUND(
        SUM(0.22 * (o.gmv - o.discount) + o.delivery_fee),
        2
    ) AS net_revenue,

    ROUND(SUM(r.rider_cost_per_order), 2)
        AS rider_cost,

    ROUND(COUNT(*) * 7, 2)
        AS packaging_cost,

    ROUND(
        SUM(0.22 * (o.gmv - o.discount) + o.delivery_fee)
        - SUM(r.rider_cost_per_order)
        - COUNT(*) * 7,
        2
    ) AS variable_contribution

FROM `zippto_powerbi_data-cleaned_orders` o

JOIN `zippto_powerbi_data-rider_hourly_cost` r
    ON o.order_hour = r.hour

WHERE o.created_at_ist >= '2026-09-28 00:00:00'
  AND o.status = 'DELIVERED'
  AND o.hour_band = 'Night'

GROUP BY o.city

ORDER BY variable_contribution ASC;

-- =====================================================
-- STEP 24: CITY-WISE NIGHT STORE FIXED COST
-- QUESTION 07
-- =====================================================

SELECT
    city,

    COUNT(*) AS night_enabled_stores,

    2300 AS cost_per_store_per_night,

    COUNT(*) * 2300 * 57 AS total_fixed_cost

FROM `zippto_powerbi_data-stores`

WHERE night_enabled = 1

GROUP BY city

ORDER BY total_fixed_cost DESC;


-- =====================================================
-- STEP 25: FINAL CITY-WISE NIGHT CONTRIBUTION
-- QUESTION 07
-- =====================================================

WITH night_orders AS (
    SELECT
        o.city,
        COUNT(*) AS night_order_count,

        SUM(
            0.22 * (o.gmv - o.discount) + o.delivery_fee
        ) AS net_revenue,

        SUM(r.rider_cost_per_order) AS rider_cost,

        COUNT(*) * 7 AS packaging_cost

    FROM `zippto_powerbi_data-cleaned_orders` o

    JOIN `zippto_powerbi_data-rider_hourly_cost` r
        ON o.order_hour = r.hour

    WHERE o.created_at_ist >= '2026-09-28 00:00:00'
      AND o.status = 'DELIVERED'
      AND o.hour_band = 'Night'

    GROUP BY o.city
),

store_cost AS (
    SELECT
        city,
        COUNT(*) * 2300 * 57 AS fixed_store_cost

    FROM `zippto_powerbi_data-stores`

    WHERE night_enabled = 1

    GROUP BY city
)

SELECT
    n.city,
    n.night_order_count,

    ROUND(n.net_revenue, 2) AS net_revenue,
    ROUND(n.rider_cost, 2) AS rider_cost,
    ROUND(n.packaging_cost, 2) AS packaging_cost,

    ROUND(COALESCE(s.fixed_store_cost, 0), 2)
        AS fixed_store_cost,

    ROUND(
        n.net_revenue
        - n.rider_cost
        - n.packaging_cost
        - COALESCE(s.fixed_store_cost, 0),
        2
    ) AS contribution_after_fixed_cost,

    ROUND(
        (
            n.net_revenue
            - n.rider_cost
            - n.packaging_cost
            - COALESCE(s.fixed_store_cost, 0)
        ) / n.night_order_count,
        2
    ) AS contribution_per_night_order

FROM night_orders n

LEFT JOIN store_cost s
    ON n.city = s.city

ORDER BY contribution_per_night_order ASC;



-- =====================================================
-- STEP 26: NIGHT CUSTOMER REPEAT RATE
-- QUESTION 08
-- =====================================================

WITH customer_night_orders AS (

    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS night_orders

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE created_at_ist >= '2026-09-28 00:00:00'
      AND status = 'DELIVERED'
      AND hour_band = 'Night'

    GROUP BY customer_id
)

SELECT
    COUNT(*) AS total_night_customers,

    SUM(night_orders >= 2) AS repeat_night_customers,

    ROUND(
        SUM(night_orders >= 2) * 100.0 / COUNT(*),
        2
    ) AS night_repeat_rate_percentage

FROM customer_night_orders;



-- =====================================================
-- STEP 27: NIGHT VS DAY REFUND RATE
-- QUESTION 09
-- =====================================================

WITH delivered AS (

    SELECT
        order_id,

        CASE
            WHEN HOUR(created_at_ist) BETWEEN 0 AND 3
            THEN 'Night'
            ELSE 'Day'
        END AS hour_band,

        gmv

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE created_at_ist >= '2026-09-28 00:00:00'
      AND status = 'DELIVERED'
),

refunds AS (

    SELECT
        order_id,
        ABS(SUM(gmv)) AS refund_gmv

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE status = 'REFUNDED'
      AND created_at_ist >= '2026-09-28 00:00:00'

    GROUP BY order_id
)

SELECT
    d.hour_band,

    ROUND(SUM(d.gmv), 2) AS delivered_gmv,

    ROUND(SUM(COALESCE(r.refund_gmv, 0)), 2)
        AS refunded_gmv,

    ROUND(
        SUM(COALESCE(r.refund_gmv, 0)) * 100.0
        / SUM(d.gmv),
        2
    ) AS refund_rate_percentage

FROM delivered d

LEFT JOIN refunds r
    ON d.order_id = r.order_id

GROUP BY d.hour_band

ORDER BY refund_rate_percentage DESC;



-- =====================================================
-- STEP 28: DUPLICATE ROWS REMOVED
-- QUESTION 10
-- =====================================================

SELECT
    340249 AS raw_order_rows,

    COUNT(*) AS cleaned_order_rows,

    340249 - COUNT(*) AS duplicate_rows_removed,

    ROUND(
        (340249 - COUNT(*)) * 100.0 / 340249,
        2
    ) AS duplicate_removal_percentage

FROM `zippto_powerbi_data-cleaned_orders`;


-- =====================================================
-- STEP 29: RAW UTC TIMESTAMP AUDIT
-- QUESTION 11
-- =====================================================

SELECT
    340249 AS raw_total_rows,

    102224 AS utc_stamped_rows,

    340249 - 102224 AS ist_or_other_rows,

    ROUND(
        102224 * 100.0 / 340249,
        2
    ) AS utc_percentage;
    
    
    
    -- =====================================================
-- STEP 31: FREE DELIVERY EXPERIMENT ANALYSIS
-- QUESTION 12
-- =====================================================

WITH customer_orders AS (

    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS night_orders

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE created_at_ist >= '2026-09-28 00:00:00'
      AND status <> 'REFUNDED'
      AND hour_band = 'Night'

    GROUP BY customer_id
),

experiment_summary AS (

    SELECT
        e.experiment_group,

        COUNT(DISTINCT e.customer_id) AS assigned_users,

        COUNT(DISTINCT CASE
            WHEN COALESCE(o.night_orders, 0) > 0
            THEN e.customer_id
        END) AS night_buyers,

        SUM(COALESCE(o.night_orders, 0)) AS total_night_orders

    FROM `zippto_powerbi_data-experiment_assignment` e

    LEFT JOIN customer_orders o
        ON e.customer_id = o.customer_id

    GROUP BY e.experiment_group
)

SELECT
    experiment_group,
    assigned_users,
    night_buyers,
    total_night_orders,

    ROUND(
        total_night_orders * 1.0 / assigned_users,
        4
    ) AS night_orders_per_user,

    ROUND(
        night_buyers * 100.0 / assigned_users,
        2
    ) AS night_buyer_percentage

FROM experiment_summary
ORDER BY experiment_group;


-- =====================================================
-- STEP 32: EXPERIMENT FREQUENCY LIFT
-- =====================================================

WITH customer_orders AS (

    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS night_orders

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE created_at_ist >= '2026-09-28 00:00:00'
      AND status <> 'REFUNDED'
      AND hour_band = 'Night'

    GROUP BY customer_id
),

group_summary AS (

    SELECT
        e.experiment_group,

        COUNT(DISTINCT e.customer_id) AS assigned_users,

        SUM(COALESCE(o.night_orders, 0)) AS total_night_orders

    FROM `zippto_powerbi_data-experiment_assignment` e

    LEFT JOIN customer_orders o
        ON e.customer_id = o.customer_id

    GROUP BY e.experiment_group
),

group_rates AS (

    SELECT
        experiment_group,

        total_night_orders * 1.0 / assigned_users
            AS orders_per_user

    FROM group_summary
)

SELECT
    ROUND(
        MAX(CASE
            WHEN experiment_group = 'Control'
            THEN orders_per_user
        END), 4
    ) AS control_orders_per_user,

    ROUND(
        MAX(CASE
            WHEN experiment_group = 'Free Delivery'
            THEN orders_per_user
        END), 4
    ) AS free_delivery_orders_per_user,

    ROUND(
        (
            MAX(CASE
                WHEN experiment_group = 'Free Delivery'
                THEN orders_per_user
            END)
            /
            MAX(CASE
                WHEN experiment_group = 'Control'
                THEN orders_per_user
            END) - 1
        ) * 100, 2
    ) AS frequency_lift_percentage

FROM group_rates;


-- =====================================================
-- STEP 33: WEEKLY EXPERIMENT PERFORMANCE
-- NOVELTY EFFECT ANALYSIS
-- =====================================================

WITH weekly_orders AS (

    SELECT
        e.customer_id,
        e.experiment_group,

        FLOOR(
            DATEDIFF(
                DATE(o.created_at_ist),
                '2026-09-28'
            ) / 7
        ) + 1 AS experiment_week,

        COUNT(DISTINCT o.order_id) AS night_orders

    FROM `zippto_powerbi_data-experiment_assignment` e

    LEFT JOIN `zippto_powerbi_data-cleaned_orders` o
        ON e.customer_id = o.customer_id
        AND o.created_at_ist >= '2026-09-28 00:00:00'
        AND o.status <> 'REFUNDED'
        AND o.hour_band = 'Night'

    GROUP BY
        e.customer_id,
        e.experiment_group,
        experiment_week
),

weekly_summary AS (

    SELECT
        experiment_week,
        experiment_group,
        COUNT(DISTINCT customer_id) AS assigned_users,
        SUM(COALESCE(night_orders, 0)) AS total_night_orders

    FROM weekly_orders

    GROUP BY experiment_week, experiment_group
),

weekly_rates AS (

    SELECT
        experiment_week,
        experiment_group,

        total_night_orders * 1.0 / assigned_users
            AS orders_per_user

    FROM weekly_summary
)

SELECT
    experiment_week,

    ROUND(MAX(CASE
        WHEN experiment_group = 'Control'
        THEN orders_per_user
    END), 4) AS control_orders_per_user,

    ROUND(MAX(CASE
        WHEN experiment_group = 'Free Delivery'
        THEN orders_per_user
    END), 4) AS free_delivery_orders_per_user,

    ROUND((
        MAX(CASE
            WHEN experiment_group = 'Free Delivery'
            THEN orders_per_user
        END)
        /
        NULLIF(MAX(CASE
            WHEN experiment_group = 'Control'
            THEN orders_per_user
        END), 0) - 1
    ) * 100, 2) AS frequency_lift_percentage

FROM weekly_rates
GROUP BY experiment_week
ORDER BY experiment_week;


-- =====================================================
-- STEP 34: EXPERIMENT GROUP AOV COMPARISON
-- =====================================================

SELECT
    e.experiment_group,

    COUNT(DISTINCT o.order_id) AS delivered_orders,

    ROUND(SUM(o.gmv), 2) AS total_gmv,

    ROUND(AVG(o.gmv), 2) AS average_order_value

FROM `zippto_powerbi_data-experiment_assignment` e

JOIN `zippto_powerbi_data-cleaned_orders` o
    ON e.customer_id = o.customer_id

WHERE o.created_at_ist >= '2026-09-28 00:00:00'
  AND o.status = 'DELIVERED'
  AND o.hour_band = 'Night'

GROUP BY e.experiment_group
ORDER BY e.experiment_group;

-- =====================================================
-- STEP 35: EXPERIMENT CONTRIBUTION PER ASSIGNED USER
-- =====================================================

WITH customer_contribution AS (

    SELECT
        customer_id,

        SUM(
            (gmv - discount) * 0.22
            + delivery_fee
            - (rider_cost_per_order)
            - 7
        ) AS contribution

    FROM (
        SELECT
            o.customer_id,
            o.gmv,
            o.discount,
            o.delivery_fee,
            r.rider_cost_per_order

        FROM `zippto_powerbi_data-cleaned_orders` o

        JOIN `zippto_powerbi_data-rider_hourly_cost` r
            ON o.order_hour = r.hour

        WHERE o.created_at_ist >= '2026-09-28 00:00:00'
          AND o.status = 'DELIVERED'
          AND o.hour_band = 'Night'
    ) AS night_orders

    GROUP BY customer_id
)

SELECT
    e.experiment_group,

    COUNT(DISTINCT e.customer_id) AS assigned_users,

    ROUND(
        SUM(COALESCE(c.contribution, 0)),
        2
    ) AS total_contribution,

    ROUND(
        SUM(COALESCE(c.contribution, 0))
        / COUNT(DISTINCT e.customer_id),
        2
    ) AS contribution_per_assigned_user

FROM `zippto_powerbi_data-experiment_assignment` e

LEFT JOIN customer_contribution c
    ON e.customer_id = c.customer_id

GROUP BY e.experiment_group
ORDER BY e.experiment_group;



-- =====================================================
-- STEP 36: FINAL NIGHT VS DAY CONTRIBUTION
-- QUESTION 06
-- =====================================================

WITH refund_impact AS (

    SELECT
        order_id,
        ABS(SUM(gmv)) * 0.22 AS refund_cost

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE status = 'REFUNDED'

    GROUP BY order_id
),

city_fixed_cost AS (

    SELECT
        city,
        SUM(night_enabled) * 2300 * 57 AS fixed_cost

    FROM `zippto_powerbi_data-stores`

    GROUP BY city
),

order_contribution AS (

    SELECT
        o.order_id,
        o.hour_band,
        o.city,

        (
            (o.gmv - o.discount) * 0.22
            + o.delivery_fee
            - r.rider_cost_per_order
            - 7
            - COALESCE(ri.refund_cost, 0)
        ) AS variable_contribution

    FROM `zippto_powerbi_data-cleaned_orders` o

    JOIN `zippto_powerbi_data-rider_hourly_cost` r
        ON o.order_hour = r.hour

    LEFT JOIN refund_impact ri
        ON o.order_id = ri.order_id

    WHERE o.created_at_ist >= '2026-09-28 00:00:00'
      AND o.status = 'DELIVERED'
),

final_contribution AS (

    SELECT
        oc.hour_band,
        oc.order_id,

        oc.variable_contribution,

        CASE
            WHEN oc.hour_band = 'Night'
            THEN COALESCE(fc.fixed_cost, 0)
            ELSE 0
        END AS allocated_fixed_cost

    FROM order_contribution oc

    LEFT JOIN city_fixed_cost fc
        ON oc.city = fc.city
)

SELECT
    hour_band,

    COUNT(DISTINCT order_id) AS delivered_orders,

    ROUND(SUM(variable_contribution), 2)
        AS variable_contribution,

    ROUND(SUM(allocated_fixed_cost), 2)
        AS fixed_store_cost,

    ROUND(
        SUM(variable_contribution)
        - SUM(allocated_fixed_cost),
        2
    ) AS final_contribution,

    ROUND(
        (
            SUM(variable_contribution)
            - SUM(allocated_fixed_cost)
        ) / COUNT(DISTINCT order_id),
        2
    ) AS contribution_per_order

FROM final_contribution

GROUP BY hour_band
ORDER BY hour_band;


-- =====================================================
-- STEP 37: CITY-WISE NIGHT CONTRIBUTION
-- QUESTION 07
-- =====================================================

WITH refund_impact AS (

    SELECT
        order_id,
        ABS(SUM(gmv)) * 0.22 AS refund_cost

    FROM `zippto_powerbi_data-cleaned_orders`
    WHERE status = 'REFUNDED'
    GROUP BY order_id
),

city_fixed_cost AS (

    SELECT
        city,
        SUM(night_enabled) * 2300 * 57 AS fixed_cost

    FROM `zippto_powerbi_data-stores`
    GROUP BY city
),

night_contribution AS (

    SELECT
        o.order_id,
        o.city,

        (o.gmv - o.discount) * 0.22
        + o.delivery_fee
        - r.rider_cost_per_order
        - 7
        - COALESCE(ri.refund_cost, 0) AS variable_contribution

    FROM `zippto_powerbi_data-cleaned_orders` o

    JOIN `zippto_powerbi_data-rider_hourly_cost` r
        ON o.order_hour = r.hour

    LEFT JOIN refund_impact ri
        ON o.order_id = ri.order_id

    WHERE o.created_at_ist >= '2026-09-28 00:00:00'
      AND o.status = 'DELIVERED'
      AND o.hour_band = 'Night'
)

SELECT
    n.city,

    COUNT(DISTINCT n.order_id) AS night_orders,

    ROUND(SUM(n.variable_contribution), 2)
        AS variable_contribution,

    ROUND(MAX(f.fixed_cost), 2)
        AS night_store_fixed_cost,

    ROUND(
        SUM(n.variable_contribution) - MAX(f.fixed_cost),
        2
    ) AS final_contribution,

    ROUND(
        (
            SUM(n.variable_contribution) - MAX(f.fixed_cost)
        ) / COUNT(DISTINCT n.order_id),
        2
    ) AS contribution_per_night_order

FROM night_contribution n

JOIN city_fixed_cost f
    ON n.city = f.city

GROUP BY n.city
ORDER BY contribution_per_night_order ASC;



-- =====================================================
-- STEP 38: EXPERIMENT ASSIGNMENT VALIDATION
-- =====================================================

SELECT
    experiment_group,

    COUNT(*) AS assigned_users,

    COUNT(DISTINCT customer_id) AS unique_customers,

    COUNT(*) - COUNT(DISTINCT customer_id)
        AS duplicate_assignments,

    SUM(
        CASE
            WHEN assigned_at IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_assignment_dates

FROM `zippto_powerbi_data-experiment_assignment`

GROUP BY experiment_group
ORDER BY experiment_group;


-- =====================================================
-- STEP 39: PRE-EXPERIMENT RANDOMIZATION BALANCE
-- M4 EXPERIMENT RELIABILITY
-- =====================================================

WITH prelaunch_activity AS (

    SELECT
        customer_id,

        COUNT(DISTINCT order_id) AS prelaunch_orders,

        SUM(gmv) AS prelaunch_gmv

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE created_at_ist < '2026-09-28 00:00:00'
      AND status = 'DELIVERED'

    GROUP BY customer_id
)

SELECT
    e.experiment_group,

    COUNT(DISTINCT e.customer_id) AS assigned_users,

    COUNT(DISTINCT CASE
        WHEN COALESCE(p.prelaunch_orders, 0) > 0
        THEN e.customer_id
    END) AS previous_buyers,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN COALESCE(p.prelaunch_orders, 0) > 0
            THEN e.customer_id
        END) * 100.0
        / COUNT(DISTINCT e.customer_id),
        2
    ) AS previous_buyer_percentage,

    ROUND(
        SUM(COALESCE(p.prelaunch_orders, 0)) * 1.0
        / COUNT(DISTINCT e.customer_id),
        4
    ) AS avg_prelaunch_orders_per_user,

    ROUND(
        SUM(COALESCE(p.prelaunch_gmv, 0)) * 1.0
        / COUNT(DISTINCT e.customer_id),
        2
    ) AS avg_prelaunch_gmv_per_user

FROM `zippto_powerbi_data-experiment_assignment` e

LEFT JOIN prelaunch_activity p
    ON e.customer_id = p.customer_id

GROUP BY e.experiment_group
ORDER BY e.experiment_group;


-- =====================================================
-- STEP 40: WEEKLY EXPERIMENT ORDER FREQUENCY
-- =====================================================

WITH weekly_customer_orders AS (

    SELECT
        e.customer_id,
        e.experiment_group,

        FLOOR(
            DATEDIFF(
                DATE(o.created_at_ist),
                '2026-09-28'
            ) / 7
        ) + 1 AS experiment_week,

        COUNT(DISTINCT o.order_id) AS night_orders

    FROM `zippto_powerbi_data-experiment_assignment` e

    JOIN `zippto_powerbi_data-cleaned_orders` o
        ON e.customer_id = o.customer_id

    WHERE o.created_at_ist >= '2026-09-28 00:00:00'
      AND o.status = 'DELIVERED'
      AND o.hour_band = 'Night'

    GROUP BY
        e.customer_id,
        e.experiment_group,
        experiment_week
)

SELECT
    experiment_week,
    experiment_group,

    COUNT(DISTINCT customer_id) AS night_buyers,

    SUM(night_orders) AS total_night_orders,

    ROUND(
        SUM(night_orders) * 1.0
        / COUNT(DISTINCT customer_id),
        4
    ) AS orders_per_night_buyer

FROM weekly_customer_orders

GROUP BY experiment_week, experiment_group

ORDER BY experiment_week, experiment_group;


-- =====================================================
-- STEP 41: CITY-WISE EXPERIMENT RANDOMIZATION
-- M4 EXPERIMENT RELIABILITY
-- =====================================================

SELECT
    e.experiment_group,
    c.city,

    COUNT(DISTINCT e.customer_id) AS assigned_users,

    ROUND(
        COUNT(DISTINCT e.customer_id) * 100.0
        / SUM(COUNT(DISTINCT e.customer_id))
            OVER (PARTITION BY e.experiment_group),
        2
    ) AS city_share_percentage

FROM `zippto_powerbi_data-experiment_assignment` e

JOIN `zippto_powerbi_data-customers` c
    ON e.customer_id = c.customer_id

GROUP BY
    e.experiment_group,
    c.city

ORDER BY
    c.city,
    e.experiment_group;
    
    
-- =====================================================
-- STEP 42: EXPERIMENT GROUP REFUND RATE
-- =====================================================

WITH delivered_orders AS (

    SELECT
        e.experiment_group,
        o.order_id,
        o.gmv

    FROM `zippto_powerbi_data-experiment_assignment` e

    JOIN `zippto_powerbi_data-cleaned_orders` o
        ON e.customer_id = o.customer_id

    WHERE o.created_at_ist >= '2026-09-28 00:00:00'
      AND o.status = 'DELIVERED'
),

refunds AS (

    SELECT
        order_id,
        ABS(SUM(gmv)) AS refunded_gmv

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE status = 'REFUNDED'

    GROUP BY order_id
)

SELECT
    d.experiment_group,

    COUNT(DISTINCT d.order_id) AS delivered_orders,

    COUNT(DISTINCT CASE
        WHEN r.order_id IS NOT NULL THEN d.order_id
    END) AS refunded_orders,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN r.order_id IS NOT NULL THEN d.order_id
        END) * 100.0
        / COUNT(DISTINCT d.order_id),
        2
    ) AS refund_order_rate_percentage,

    ROUND(
        SUM(COALESCE(r.refunded_gmv, 0)),
        2
    ) AS refunded_gmv,

    ROUND(
        SUM(COALESCE(r.refunded_gmv, 0)) * 100.0
        / SUM(d.gmv),
        2
    ) AS refund_gmv_rate_percentage

FROM delivered_orders d

LEFT JOIN refunds r
    ON d.order_id = r.order_id

GROUP BY d.experiment_group
ORDER BY d.experiment_group;



-- =====================================================
-- STEP 43: FINAL EXPERIMENT SUMMARY
-- =====================================================

WITH night_orders AS (

    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS night_order_count,
        SUM(gmv) AS night_gmv

    FROM `zippto_powerbi_data-cleaned_orders`

    WHERE created_at_ist >= '2026-09-28 00:00:00'
      AND status = 'DELIVERED'
      AND hour_band = 'Night'

    GROUP BY customer_id
),

experiment_summary AS (

    SELECT
        e.experiment_group,

        COUNT(DISTINCT e.customer_id) AS assigned_users,

        COUNT(DISTINCT CASE
            WHEN COALESCE(n.night_order_count, 0) > 0
            THEN e.customer_id
        END) AS night_buyers,

        SUM(COALESCE(n.night_order_count, 0))
            AS total_night_orders,

        SUM(COALESCE(n.night_gmv, 0))
            AS total_night_gmv

    FROM `zippto_powerbi_data-experiment_assignment` e

    LEFT JOIN night_orders n
        ON e.customer_id = n.customer_id

    GROUP BY e.experiment_group
)

SELECT
    experiment_group,
    assigned_users,
    night_buyers,
    total_night_orders,

    ROUND(
        total_night_orders * 1.0 / assigned_users,
        4
    ) AS night_orders_per_user,

    ROUND(
        night_buyers * 100.0 / assigned_users,
        2
    ) AS night_buyer_percentage,

    ROUND(
        total_night_gmv / NULLIF(total_night_orders, 0),
        2
    ) AS night_aov

FROM experiment_summary
ORDER BY experiment_group;


    