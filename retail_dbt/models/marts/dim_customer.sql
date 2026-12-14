WITH customers AS (

    SELECT
        customer_id,
        first_name,
        last_name,
        email,
        phone,
        signup_date,
        is_active,
        created_at,
        updated_at

    FROM {{ ref('stg_customers') }}

),

final AS (

    SELECT
        ROW_NUMBER() OVER (
            ORDER BY customer_id
        ) AS customer_key,

        customer_id,
        first_name,
        last_name,

        CONCAT(
            first_name,
            ' ',
            last_name
        ) AS full_name,

        email,
        phone,
        signup_date,
        is_active,
        created_at,
        updated_at

    FROM customers

)

SELECT *
FROM final