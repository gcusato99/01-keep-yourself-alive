-- Profile product descriptions on usable purchase-item IDs.
WITH products AS (
    SELECT product_key,
        COUNT(*) AS item_observations,
        COUNT(DISTINCT TO_JSON_STRING(STRUCT(item_name, item_brand, item_category)))
            AS attribute_combinations,
        COUNT(DISTINCT item_name) AS distinct_names,
        COUNTIF(item_name IS NULL OR LOWER(TRIM(item_name)) IN ('', '(not set)'))
            AS missing_or_placeholder_names
    FROM silver.stg_purchase_items
    WHERE product_key IS NOT NULL
    GROUP BY product_key
)
SELECT COUNT(*) AS usable_products,
    SUM(item_observations) AS valid_id_item_lines,
    COUNTIF(attribute_combinations > 1) AS products_with_attribute_conflicts,
    COUNTIF(distinct_names > 1) AS products_with_name_conflicts,
    SUM(missing_or_placeholder_names) AS incomplete_name_lines,
    MAX(attribute_combinations) AS max_attribute_combinations
FROM products;
