-- CUSTOMER LIFETIME VALUE AND CUSTOMER SEGMENTATION

WITH customer_revenue AS (

    SELECT
        dc.customer_id,
        dc.full_name,
        dc.email,

        COUNT(DISTINCT f.order_id) AS total_orders,

        COALESCE(
            SUM(f.net_revenue),
            0
        ) AS lifetime_value

    FROM analytics.dim_customer dc

    LEFT JOIN analytics.fact_order_items f
        ON dc.customer_key = f.customer_key

    GROUP BY
        dc.customer_id,
        dc.full_name,
        dc.email

),

customer_metrics AS (

    SELECT
        customer_id,
        full_name,
        email,
        total_orders,
        lifetime_value,

        CASE
            WHEN total_orders > 0
            THEN lifetime_value / total_orders
            ELSE 0
        END AS average_order_value

    FROM customer_revenue

),

customer_segments AS (

    SELECT
        *,

        NTILE(4) OVER (
            ORDER BY lifetime_value DESC
        ) AS customer_tier_rank

    FROM customer_metrics

)

SELECT
    customer_id,
    full_name,
    email,
    total_orders,

    ROUND(lifetime_value, 2) AS lifetime_value,

    ROUND(average_order_value, 2) AS average_order_value,

    CASE
        WHEN total_orders = 0 THEN 'No Purchase'
        WHEN customer_tier_rank = 1 THEN 'Platinum'
        WHEN customer_tier_rank = 2 THEN 'Gold'
        WHEN customer_tier_rank = 3 THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier

FROM customer_segments

ORDER BY lifetime_value DESC;