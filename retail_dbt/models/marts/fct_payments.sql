WITH payments AS (

    SELECT
        payment_id,
        order_id,
        payment_method,
        payment_status,
        amount,
        transaction_ref,
        paid_at,
        created_at,
        updated_at

    FROM {{ ref('stg_payments') }}

),

payment_mapping AS (

    SELECT
        payment_status,
        reporting_category,
        successful_payment

    FROM {{ ref('payment_status_mapping') }}

),

final AS (

    SELECT
        p.payment_id,
        p.order_id,
        p.payment_method,
        p.payment_status,
        p.amount,
        p.transaction_ref,
        p.paid_at,
        p.created_at,
        p.updated_at,

        m.reporting_category,
        m.successful_payment

    FROM payments p

    LEFT JOIN payment_mapping m
        ON LOWER(TRIM(p.payment_status)) = m.payment_status

)

SELECT *
FROM final