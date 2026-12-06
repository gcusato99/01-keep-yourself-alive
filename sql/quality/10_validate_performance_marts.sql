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
    FROM gold.mart_product_performance AS m
    LEFT JOIN gold.dim_date AS d USING (date_key)
    LEFT JOIN gold.dim_products AS p USING (product_key)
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
    FROM gold.mart_acquisition_performance AS m
    LEFT JOIN gold.dim_date AS d USING (date_key)
    LEFT JOIN gold.dim_traffic_source AS t USING (traffic_source_key)
    LEFT JOIN gold.dim_devices AS v USING (device_key)
)
SELECT * FROM products CROSS JOIN acquisition;
