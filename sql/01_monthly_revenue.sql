-- MONTHLY REVENUE ANALYSIS
-- Compare monthly revenue with the previous month.

WITH monthly_revenue AS (

    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,

        SUM(net_revenue) AS total_revenue

    FROM analytics.fact_order_items

    WHERE order_date IS NOT NULL

    GROUP BY DATE_TRUNC('month', order_date)

),

revenue_comparison AS (

    SELECT
        sales_month,
        total_revenue,

        LAG(total_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM monthly_revenue

)

SELECT
    sales_month,
    ROUND(total_revenue, 2) AS total_revenue,

    ROUND(previous_month_revenue, 2)
        AS previous_month_revenue,

    ROUND(
        total_revenue - previous_month_revenue,
        2
    ) AS revenue_difference,

    ROUND(
        (
            (total_revenue - previous_month_revenue)
            / NULLIF(previous_month_revenue, 0)
        ) * 100,
        2
    ) AS percentage_change

FROM revenue_comparison

ORDER BY sales_month;