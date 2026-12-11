WITH validation AS (
-- Aggregate each mart independently and validate logical relationships.
WITH products AS (
    SELECT COUNT(*) AS product_day_rows,
        COUNT(DISTINCT TO_JSON_STRING(STRUCT(m.date_key, m.product_key)))
            AS distinct_product_day_keys,
        COUNT(DISTINCT m.product_key) AS sold_products,
        SUM(m.item_lines) AS item_lines,
        SUM(m.units_sold) AS units_sold,
        ROUND(SUM(m.candidate_item_revenue_usd), 2) AS item_revenue_usd,
        COUNTIF(d.date_key IS NULL OR p.product_key IS NULL) AS product_orphans
    FROM {{ ref('mart_product_performance') }} AS m
    LEFT JOIN {{ ref('dim_date') }} AS d USING (date_key)
    LEFT JOIN {{ ref('dim_products') }} AS p USING (product_key)
),
acquisition AS (
    SELECT COUNT(*) AS acquisition_segment_rows,
        COUNT(DISTINCT TO_JSON_STRING(STRUCT(m.date_key, m.traffic_source_key, m.device_key)))
            AS distinct_acquisition_keys,
        SUM(m.sessions) AS sessions,
        SUM(m.converting_sessions) AS converting_sessions,
        SUM(m.product_view_sessions) AS product_view_sessions,
        SUM(m.cart_sessions) AS cart_sessions,
        SUM(m.checkout_sessions) AS checkout_sessions,
        SUM(m.ordered_purchase_sessions) AS ordered_purchase_sessions,
        SUM(m.candidate_transactions) AS candidate_transactions,
        ROUND(SUM(m.candidate_revenue_usd), 2) AS candidate_revenue_usd,
        COUNTIF(d.date_key IS NULL OR t.traffic_source_key IS NULL
            OR v.device_key IS NULL) AS acquisition_orphans,
        COUNTIF(m.product_view_sessions > m.sessions
            OR m.cart_sessions > m.product_view_sessions
            OR m.checkout_sessions > m.cart_sessions
            OR m.ordered_purchase_sessions > m.checkout_sessions
            OR m.ordered_purchase_sessions > m.converting_sessions
            OR m.converting_sessions > m.sessions) AS invalid_funnel_segments
    FROM {{ ref('mart_acquisition_performance') }} AS m
    LEFT JOIN {{ ref('dim_date') }} AS d USING (date_key)
    LEFT JOIN {{ ref('dim_traffic_source') }} AS t USING (traffic_source_key)
    LEFT JOIN {{ ref('dim_devices') }} AS v USING (device_key)
)
SELECT * FROM products CROSS JOIN acquisition
)
SELECT *
FROM validation
WHERE product_day_rows IS DISTINCT FROM 8753
    OR distinct_product_day_keys IS DISTINCT FROM 8753
    OR sold_products IS DISTINCT FROM 789
    OR item_lines IS DISTINCT FROM 13274
    OR units_sold IS DISTINCT FROM 19530
    OR item_revenue_usd IS DISTINCT FROM 308751
    OR product_orphans IS DISTINCT FROM 0
    OR acquisition_segment_rows IS DISTINCT FROM 18765
    OR distinct_acquisition_keys IS DISTINCT FROM 18765
    OR sessions IS DISTINCT FROM 360129
    OR converting_sessions IS DISTINCT FROM 4848
    OR product_view_sessions IS DISTINCT FROM 77020
    OR cart_sessions IS DISTINCT FROM 14380
    OR checkout_sessions IS DISTINCT FROM 5187
    OR ordered_purchase_sessions IS DISTINCT FROM 2778
    OR candidate_transactions IS DISTINCT FROM 4466
    OR candidate_revenue_usd IS DISTINCT FROM 308830
    OR acquisition_orphans IS DISTINCT FROM 0
    OR invalid_funnel_segments IS DISTINCT FROM 0
