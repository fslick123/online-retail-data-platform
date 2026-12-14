WITH products AS (

    SELECT
        product_id,
        category_id,
        sku,
        product_name,
        unit_price,
        cost_price,
        is_active,
        created_at,
        updated_at

    FROM {{ ref('stg_products') }}

),

categories AS (

    SELECT
        category_id,
        category_name,
        description AS category_description

    FROM {{ ref('stg_categories') }}

),

final AS (

    SELECT
        ROW_NUMBER() OVER (
            ORDER BY p.product_id
        ) AS product_key,

        p.product_id,
        p.category_id,
        c.category_name,
        c.category_description,
        p.sku,
        p.product_name,
        p.unit_price,
        p.cost_price,
        p.is_active,
        p.created_at,
        p.updated_at

    FROM products p

    LEFT JOIN categories c
        ON p.category_id = c.category_id

)

SELECT *
FROM final