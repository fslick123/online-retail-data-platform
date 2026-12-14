SELECT
    order_id,
    customer_id,
    shipping_address_id,
    order_date,
    TRIM(status) AS status,
    total_amount,
    created_at,
    updated_at

FROM {{ source('retail', 'orders') }}

WHERE order_id IS NOT NULL