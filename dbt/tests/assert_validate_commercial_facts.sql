WITH validation AS (
-- Validate each grain independently; avoid multiplying transaction revenue by item rows.
WITH products AS (
    SELECT COUNT(*) AS product_rows,
        COUNT(DISTINCT product_key) AS distinct_product_keys,
        COUNTIF(product_key IS NULL) AS null_product_keys,
        COUNTIF(has_attribute_conflict) AS product_conflicts
    FROM {{ ref('dim_products') }}
),
purchases AS (
    SELECT COUNT(*) AS transaction_rows,
        COUNT(DISTINCT p.transaction_key) AS distinct_transaction_keys,
        SUM(p.source_purchase_events) AS represented_purchase_events,
        COUNTIF(NOT p.revenue_consistent) AS unsafe_revenue_groups,
        COUNTIF(NOT p.commercial_payload_consistent) AS payload_conflicts,
        ROUND(SUM(p.candidate_revenue_usd), 2) AS candidate_revenue_usd,
        ROUND(SUM(p.repeated_event_revenue_usd), 2) AS repeated_revenue_usd,
        SUM(IF(p.revenue_consistent AND p.commercial_payload_consistent,
            p.representative_item_count, 0)) AS expected_item_rows,
        COUNTIF(d.date_key IS NULL OR u.user_key IS NULL
            OR s.session_key IS NULL OR e.event_key IS NULL) AS purchase_orphans
    FROM {{ ref('fact_purchases') }} AS p
    LEFT JOIN {{ ref('dim_date') }} AS d ON p.date_key = d.date_key
    LEFT JOIN {{ ref('dim_users') }} AS u ON p.user_key = u.user_key
    LEFT JOIN {{ ref('fact_sessions') }} AS s ON p.session_key = s.session_key
        AND p.user_key = s.user_key
    LEFT JOIN {{ ref('fact_events') }} AS e ON p.representative_event_key = e.event_key
        AND p.user_key = e.user_key AND p.session_key = e.session_key
        AND e.event_name = 'purchase'
),
items AS (
    SELECT COUNT(*) AS item_rows,
        COUNT(DISTINCT i.purchase_item_key) AS distinct_item_keys,
        COUNTIF(i.invalid_product_id) AS invalid_product_lines,
        COUNTIF(i.incomplete_commercial_fields) AS incomplete_item_lines,
        ROUND(SUM(i.item_revenue_usd), 2) AS selected_item_revenue_usd,
        COUNTIF((i.product_key IS NOT NULL AND d.product_key IS NULL)
            OR p.transaction_key IS NULL OR u.user_key IS NULL
            OR dt.date_key IS NULL) AS item_orphans
    FROM {{ ref('fact_purchase_items') }} AS i
    LEFT JOIN {{ ref('dim_products') }} AS d ON i.product_key = d.product_key
    LEFT JOIN {{ ref('fact_purchases') }} AS p ON i.transaction_key = p.transaction_key
        AND i.event_key = p.representative_event_key
    LEFT JOIN {{ ref('dim_users') }} AS u ON i.user_key = u.user_key
    LEFT JOIN {{ ref('dim_date') }} AS dt ON i.date_key = dt.date_key
),
unresolved AS (
    SELECT COUNT(*) AS unresolved_id_events,
        ROUND(SUM(purchase_revenue_usd), 2) AS unresolved_revenue_usd
    FROM {{ ref('stg_purchase_events') }}
    WHERE transaction_key IS NULL
)
SELECT *, ROUND(candidate_revenue_usd + repeated_revenue_usd
    + unresolved_revenue_usd, 2) AS reconstructed_raw_revenue_usd
FROM products CROSS JOIN purchases CROSS JOIN items CROSS JOIN unresolved
)
SELECT *
FROM validation
WHERE product_rows IS DISTINCT FROM 809
    OR distinct_product_keys IS DISTINCT FROM 809
    OR null_product_keys IS DISTINCT FROM 0
    OR product_conflicts IS DISTINCT FROM 154
    OR transaction_rows IS DISTINCT FROM 4466
    OR distinct_transaction_keys IS DISTINCT FROM 4466
    OR represented_purchase_events IS DISTINCT FROM 4786
    OR unsafe_revenue_groups IS DISTINCT FROM 0
    OR payload_conflicts IS DISTINCT FROM 0
    OR candidate_revenue_usd IS DISTINCT FROM 308830
    OR repeated_revenue_usd IS DISTINCT FROM 21518
    OR expected_item_rows IS DISTINCT FROM 13274
    OR item_rows IS DISTINCT FROM 13274
    OR distinct_item_keys IS DISTINCT FROM 13274
    OR invalid_product_lines IS DISTINCT FROM 0
    OR incomplete_item_lines IS DISTINCT FROM 0
    OR selected_item_revenue_usd IS DISTINCT FROM 308751
    OR purchase_orphans IS DISTINCT FROM 0
    OR item_orphans IS DISTINCT FROM 0
    OR unresolved_id_events IS DISTINCT FROM 906
    OR unresolved_revenue_usd IS DISTINCT FROM 31817
    OR reconstructed_raw_revenue_usd IS DISTINCT FROM 362165
