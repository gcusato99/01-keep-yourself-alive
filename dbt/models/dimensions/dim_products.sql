-- Canonical product attributes from purchase observations, not an external product master.
WITH combinations AS (
    SELECT product_key, item_name, item_brand, item_category,
        COUNT(*) AS observation_count
    FROM {{ ref('stg_purchase_items') }}
    WHERE product_key IS NOT NULL
    GROUP BY product_key, item_name, item_brand, item_category
),
ranked AS (
    SELECT *,
        COUNT(*) OVER (PARTITION BY product_key) AS attribute_combinations,
        ROW_NUMBER() OVER (
            PARTITION BY product_key
            ORDER BY
                IF(LOWER(TRIM(item_name)) NOT IN ('', '(not set)')
                    AND LOWER(TRIM(item_brand)) NOT IN ('', '(not set)')
                    AND LOWER(TRIM(item_category)) NOT IN ('', '(not set)'), 1, 0) DESC,
                observation_count DESC,
                TO_JSON_STRING(STRUCT(item_name, item_brand, item_category))
        ) AS rn
    FROM combinations
)
SELECT * EXCEPT(rn),
    attribute_combinations > 1 AS has_attribute_conflict
FROM ranked
WHERE rn = 1
