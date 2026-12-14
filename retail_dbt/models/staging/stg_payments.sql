SELECT
    payment_id,
    order_id,
    TRIM(payment_method) AS payment_method,
    TRIM(payment_status) AS payment_status,
    amount,
    TRIM(transaction_ref) AS transaction_ref,
    paid_at,
    created_at,
    updated_at

FROM {{ source('retail', 'payments') }}

WHERE payment_id IS NOT NULL