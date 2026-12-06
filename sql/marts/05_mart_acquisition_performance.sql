-- Grain: session start date x observed user-acquisition attributes x first device.
-- Revenue is attributed to the session's first observed date, not purchase date.
CREATE OR REPLACE VIEW gold.mart_acquisition_performance AS
WITH purchase_by_session AS (
    SELECT session_key,
        COUNT(*) AS candidate_transactions,
        SUM(candidate_revenue_usd) AS candidate_revenue_usd
    FROM gold.fact_purchases
    WHERE revenue_consistent
    GROUP BY session_key
),
aggregated AS (
    SELECT f.date_key, f.traffic_source_key, f.device_key,
        COUNT(*) AS sessions,
        COUNTIF(f.has_purchase) AS converting_sessions,
        COUNTIF(f.reached_product_view) AS product_view_sessions,
        COUNTIF(f.reached_cart) AS cart_sessions,
        COUNTIF(f.reached_checkout) AS checkout_sessions,
        COUNTIF(f.completed_funnel) AS ordered_purchase_sessions,
        SUM(COALESCE(p.candidate_transactions, 0)) AS candidate_transactions,
        SUM(COALESCE(p.candidate_revenue_usd, 0)) AS candidate_revenue_usd
    FROM gold.mart_session_funnel AS f
    LEFT JOIN purchase_by_session AS p USING (session_key)
    GROUP BY f.date_key, f.traffic_source_key, f.device_key
)
SELECT *,
    SAFE_DIVIDE(converting_sessions, sessions) AS session_conversion_rate,
    SAFE_DIVIDE(cart_sessions, product_view_sessions) AS view_to_cart_rate,
    SAFE_DIVIDE(ordered_purchase_sessions, checkout_sessions)
        AS checkout_completion_rate,
    SAFE_DIVIDE(candidate_revenue_usd, sessions) AS candidate_revenue_per_session_usd
FROM aggregated;
