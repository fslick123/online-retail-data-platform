-- NEW VS RETURNING CUSTOMERS EACH MONTH

WITH customer_first_order AS (

    SELECT
        customer_id,
        MIN(order_date)::date AS first_order_date

    FROM analytics.fact_order_items

    WHERE order_date IS NOT NULL

    GROUP BY customer_id

),

monthly_customer_activity AS (

    SELECT DISTINCT
        customer_id,
        DATE_TRUNC('month', order_date)::date AS sales_month

    FROM analytics.fact_order_items

    WHERE order_date IS NOT NULL

),

customer_classification AS (

    SELECT
        m.sales_month,
        m.customer_id,

        CASE
            WHEN DATE_TRUNC('month', f.first_order_date)::date
                 = m.sales_month
            THEN 'New Customer'
            ELSE 'Returning Customer'
        END AS customer_type

    FROM monthly_customer_activity m

    INNER JOIN customer_first_order f
        ON m.customer_id = f.customer_id

)

SELECT
    sales_month,

    COUNT(DISTINCT customer_id) AS total_customers,

    COUNT(DISTINCT customer_id) FILTER (
        WHERE customer_type = 'New Customer'
    ) AS new_customers,

    COUNT(DISTINCT customer_id) FILTER (
        WHERE customer_type = 'Returning Customer'
    ) AS returning_customers,

    ROUND(
        COUNT(DISTINCT customer_id) FILTER (
            WHERE customer_type = 'Returning Customer'
        ) * 100.0 /
        NULLIF(COUNT(DISTINCT customer_id), 0),
        2
    ) AS returning_customer_percentage

FROM customer_classification

GROUP BY sales_month

ORDER BY sales_month;