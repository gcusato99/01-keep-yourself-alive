-- Check NULL completeness across the full observation window.
SELECT
    COUNT(*) AS total_events,
    COUNTIF(user_pseudo_id IS NULL) AS missing_user_id,
    COUNTIF(event_name IS NULL) AS missing_event_name,
    COUNTIF(event_timestamp IS NULL) AS missing_timestamp,
    COUNTIF(event_date IS NULL) AS missing_date
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131';
