SELECT
    category_id,
    TRIM(category_name) AS category_name,
    TRIM(description) AS description,
    created_at,
    updated_at

FROM {{ source('retail', 'categories') }}

WHERE category_id IS NOT NULL