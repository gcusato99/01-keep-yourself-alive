-- Extract nested session IDs without expanding the event grain.
-- LIMIT provides a sample, not a deterministic ordering.
SELECT
    user_pseudo_id,
    event_name,
    TIMESTAMP_MICROS(event_timestamp) AS event_time,
    (
        SELECT MAX(ep.value.int_value)
        FROM UNNEST(event_params) AS ep
        WHERE ep.key = 'ga_session_id'
    ) AS session_id,
    device.category AS device_type,
    geo.country AS country
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20210131`
LIMIT 100;
