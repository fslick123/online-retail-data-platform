-- TOP 5 PRODUCTS BY REVENUE WITHIN EACH CATEGORY

WITH product_revenue AS (

    SELECT
        dp.category_name,
        dp.product_id,
        dp.product_name,

        SUM(f.net_revenue) AS total_revenue

    FROM analytics.fact_order_items f

    INNER JOIN analytics.dim_product dp
        ON f.product_key = dp.product_key

    GROUP BY
        dp.category_name,
        dp.product_id,
        dp.product_name

),

ranked_products AS (

    SELECT
        category_name,
        product_id,
        product_name,
        total_revenue,

        DENSE_RANK() OVER (
            PARTITION BY category_name
            ORDER BY total_revenue DESC
        ) AS product_rank

    FROM product_revenue

)

SELECT
    category_name,
    product_id,
    product_name,
    ROUND(total_revenue, 2) AS total_revenue,
    product_rank

FROM ranked_products

WHERE product_rank <= 5

ORDER BY
    category_name,
    product_rank;