-- Full-window acquisition medium performance; this is user acquisition, not session attribution.
SELECT t.acquisition_medium,
    SUM(m.sessions) AS sessions,
    SUM(m.converting_sessions) AS converting_sessions,
    ROUND(100 * SAFE_DIVIDE(SUM(m.converting_sessions), SUM(m.sessions)), 4)
        AS conversion_pct,
    ROUND(100 * SAFE_DIVIDE(SUM(m.cart_sessions), SUM(m.product_view_sessions)), 4)
        AS view_to_cart_pct,
    ROUND(SUM(m.candidate_revenue_usd), 2) AS candidate_revenue_usd,
    ROUND(SAFE_DIVIDE(SUM(m.candidate_revenue_usd), SUM(m.sessions)), 2)
        AS candidate_revenue_per_session_usd
FROM gold.mart_acquisition_performance AS m
JOIN gold.dim_traffic_source AS t USING (traffic_source_key)
GROUP BY t.acquisition_medium
ORDER BY sessions DESC;
