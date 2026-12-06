-- Validate fact grain, preservation of counts and dimension relationships.
SELECT
    'fact_events' AS fact_name,
    COUNT(*) AS row_count,
    COUNT(DISTINCT f.event_key) AS distinct_keys,
    SUM(f.event_count) AS represented_events,
    COUNTIF(f.event_name = 'purchase') AS represented_purchase_events,
    COUNTIF(d.date_key IS NULL OR u.user_key IS NULL
        OR v.device_key IS NULL OR g.geography_key IS NULL
        OR t.traffic_source_key IS NULL OR e.event_name IS NULL) AS orphan_rows
FROM gold.fact_events AS f
LEFT JOIN gold.dim_date AS d USING (date_key)
LEFT JOIN gold.dim_users AS u USING (user_key)
LEFT JOIN gold.dim_devices AS v USING (device_key)
LEFT JOIN gold.dim_geography AS g USING (geography_key)
LEFT JOIN gold.dim_traffic_source AS t USING (traffic_source_key)
LEFT JOIN gold.dim_event_types AS e USING (event_name)
UNION ALL
SELECT
    'fact_sessions',
    COUNT(*),
    COUNT(DISTINCT f.session_key),
    SUM(f.event_count),
    SUM(f.purchase_event_count),
    COUNTIF(d.date_key IS NULL OR u.user_key IS NULL
        OR v.device_key IS NULL OR g.geography_key IS NULL
        OR t.traffic_source_key IS NULL)
FROM gold.fact_sessions AS f
LEFT JOIN gold.dim_date AS d USING (date_key)
LEFT JOIN gold.dim_users AS u USING (user_key)
LEFT JOIN gold.dim_devices AS v USING (device_key)
LEFT JOIN gold.dim_geography AS g USING (geography_key)
LEFT JOIN gold.dim_traffic_source AS t USING (traffic_source_key);
