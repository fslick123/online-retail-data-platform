WITH order_dates AS (

    SELECT DISTINCT
        order_date::date AS full_date

    FROM {{ ref('stg_orders') }}

    WHERE order_date IS NOT NULL

),

final AS (

    SELECT
        TO_CHAR(full_date, 'YYYYMMDD')::integer AS date_key,

        full_date,

        EXTRACT(DAY FROM full_date)::integer AS day,

        EXTRACT(MONTH FROM full_date)::integer AS month,

        TO_CHAR(full_date, 'Month') AS month_name,

        EXTRACT(QUARTER FROM full_date)::integer AS quarter,

        EXTRACT(YEAR FROM full_date)::integer AS year,

        TO_CHAR(full_date, 'Day') AS day_name,

        CASE
            WHEN EXTRACT(ISODOW FROM full_date) IN (6, 7)
            THEN TRUE
            ELSE FALSE
        END AS is_weekend

    FROM order_dates

)

SELECT *
FROM final