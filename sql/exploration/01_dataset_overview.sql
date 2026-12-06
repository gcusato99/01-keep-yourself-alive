-- Profile the complete historical GA4 sample.
-- COUNT(DISTINCT ...) excludes NULL identifiers.
SELECT
    MIN(event_date) AS first_date,
    MAX(event_date) AS last_date,
    COUNT(*) AS total_events,
    COUNT(DISTINCT user_pseudo_id) AS unique_users,
    COUNT(DISTINCT event_name) AS event_types
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';
