-- Describe elapsed observed session spans, not active engagement time.
WITH events AS (
    SELECT
        user_pseudo_id,
        event_timestamp,
        (
            SELECT MAX(ep.value.int_value)
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
        ) AS session_id
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
sessions AS (
    SELECT user_pseudo_id, session_id,
        (MAX(event_timestamp) - MIN(event_timestamp)) / 1000000.0 AS duration_seconds
    FROM events
    GROUP BY user_pseudo_id, session_id
)
SELECT
    COUNT(*) AS total_sessions,
    COUNTIF(duration_seconds = 0) AS zero_duration,
    COUNTIF(duration_seconds > 1800) AS over_30_minutes,
    COUNTIF(duration_seconds > 3600) AS over_1_hour,
    COUNTIF(duration_seconds > 86400) AS over_24_hours,
    APPROX_QUANTILES(duration_seconds, 100)[OFFSET(50)] AS median_duration,
    APPROX_QUANTILES(duration_seconds, 100)[OFFSET(90)] AS p90_duration,
    APPROX_QUANTILES(duration_seconds, 100)[OFFSET(95)] AS p95_duration,
    APPROX_QUANTILES(duration_seconds, 100)[OFFSET(99)] AS p99_duration
FROM sessions;
