WITH purchases AS (
    SELECT
        COUNT(*) AS purchase_events,
        COUNT(DISTINCT transaction_key) AS candidate_transactions,
        COUNTIF(transaction_key IS NULL) AS unresolved_events,
        ROUND(SUM(purchase_revenue_usd), 2) AS raw_revenue
    FROM {{ ref('stg_purchase_events') }}
),

items AS (
    SELECT
        COUNT(*) AS item_lines,
        COUNTIF(invalid_product_id) AS invalid_products,
        COUNTIF(incomplete_commercial_fields) AS incomplete_items,
        ROUND(SUM(item_revenue_usd), 2) AS item_revenue
    FROM {{ ref('stg_purchase_items') }}
)

SELECT *
FROM purchases
CROSS JOIN items
WHERE purchase_events != 5692
   OR candidate_transactions != 4466
   OR unresolved_events != 906
   OR raw_revenue IS DISTINCT FROM 362165
   OR item_lines != 16003
   OR invalid_products != 448
   OR incomplete_items != 448
   OR item_revenue IS DISTINCT FROM 362110