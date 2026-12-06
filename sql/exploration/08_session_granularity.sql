-- Profile the proposed user-session grain and observed time spans.
WITH events AS (
    SELECT user_pseudo_id, event_name, event_timestamp,
        (SELECT MAX(ep.value.int_value)
         FROM UNNEST(event_params) AS ep
         WHERE ep.key = 'ga_session_id') AS session_id
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
sessions AS (
    SELECT user_pseudo_id, session_id,
        COUNT(*) AS event_count,
        COUNTIF(event_name = 'session_start') AS session_starts,
        (MAX(event_timestamp) - MIN(event_timestamp)) / 1000000.0 AS duration_seconds
    FROM events
    GROUP BY user_pseudo_id, session_id
)
SELECT COUNT(*) AS total_sessions,
    COUNT(DISTINCT session_id) AS distinct_session_ids,
    COUNTIF(session_starts = 0) AS sessions_without_start,
    COUNTIF(session_starts > 1) AS sessions_with_multiple_starts,
    ROUND(AVG(event_count), 2) AS avg_events_per_session,
    ROUND(AVG(duration_seconds), 2) AS avg_duration_seconds,
    MAX(duration_seconds) AS max_duration_seconds
FROM sessions;
