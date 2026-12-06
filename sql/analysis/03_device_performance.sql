-- Full-window device-level funnel and attributed revenue.
SELECT d.device_type,
    SUM(m.sessions) AS sessions,
    SUM(m.converting_sessions) AS converting_sessions,
    ROUND(100 * SAFE_DIVIDE(SUM(m.converting_sessions), SUM(m.sessions)), 4)
        AS conversion_pct,
    ROUND(100 * SAFE_DIVIDE(SUM(m.cart_sessions), SUM(m.product_view_sessions)), 4)
        AS view_to_cart_pct,
    ROUND(100 * SAFE_DIVIDE(SUM(m.ordered_purchase_sessions), SUM(m.checkout_sessions)), 4)
        AS checkout_completion_pct,
    ROUND(SUM(m.candidate_revenue_usd), 2) AS candidate_revenue_usd
FROM gold.mart_acquisition_performance AS m
JOIN gold.dim_devices AS d USING (device_key)
GROUP BY d.device_type
ORDER BY sessions DESC;
