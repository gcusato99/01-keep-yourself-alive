-- Verify composite event key uniqueness within the historical sample.
WITH events AS (
    SELECT user_pseudo_id, event_timestamp, event_name,
        (SELECT MAX(ep.value.int_value)
         FROM UNNEST(event_params) AS ep
         WHERE ep.key = 'ga_session_id') AS session_id
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
),
event_keys AS (
    SELECT user_pseudo_id, session_id, event_timestamp, event_name,
        COUNT(*) AS occurrences
    FROM events
    GROUP BY user_pseudo_id, session_id, event_timestamp, event_name
)
SELECT SUM(occurrences) AS total_events,
    COUNT(*) AS distinct_event_keys,
    COUNTIF(occurrences > 1) AS repeated_event_keys,
    SUM(occurrences - 1) AS excess_occurrences,
    MAX(occurrences) AS max_key_occurrences
FROM event_keys;
