{{
    config(
        materialized='incremental',
        unique_key='order_item_id',
        incremental_strategy='delete+insert'
    )
}}

WITH order_items AS (

    SELECT
        order_item_id,
        order_id,
        product_id,
        quantity,
        unit_price,
        discount_pct,
        created_at,
        updated_at

    FROM {{ ref('stg_order_items') }}

),

orders AS (

    SELECT
        order_id,
        customer_id,
        order_date,
        status,
        updated_at AS order_updated_at

    FROM {{ ref('stg_orders') }}

),

enriched AS (

    SELECT
        oi.order_item_id,
        oi.order_id,

        dc.customer_key,
        dp.product_key,
        dd.date_key,

        o.customer_id,
        oi.product_id,

        o.order_date,
        o.status AS order_status,

        oi.quantity,
        oi.unit_price,
        COALESCE(oi.discount_pct, 0) AS discount_pct,

        oi.quantity * oi.unit_price
            AS gross_revenue,

        oi.quantity * oi.unit_price
            * COALESCE(oi.discount_pct, 0)
            AS discount_amount,

        oi.quantity * oi.unit_price
            * (1 - COALESCE(oi.discount_pct, 0))
            AS net_revenue,

        oi.created_at,

        GREATEST(
            COALESCE(oi.updated_at, oi.created_at),
            COALESCE(o.order_updated_at, oi.created_at),
            COALESCE(
                dp.updated_at,
                oi.created_at
            ),
            COALESCE(
                dc.updated_at,
                oi.created_at
            )
        ) AS source_updated_at

    FROM order_items oi

    LEFT JOIN orders o
        ON oi.order_id = o.order_id

    LEFT JOIN {{ ref('dim_customer') }} dc
        ON o.customer_id = dc.customer_id

    LEFT JOIN {{ ref('dim_product') }} dp
        ON oi.product_id = dp.product_id

    LEFT JOIN {{ ref('dim_date') }} dd
        ON o.order_date::date = dd.full_date

)

SELECT *
FROM enriched

{% if is_incremental() %}

WHERE source_updated_at >= (
    SELECT COALESCE(
        MAX(source_updated_at),
        '1900-01-01'::timestamptz
    )
    FROM {{ this }}
)

{% endif %}