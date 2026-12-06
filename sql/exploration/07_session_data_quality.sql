-- Validate session parameter cardinality, completeness and positivity.
WITH session_profile AS (
    SELECT
        user_pseudo_id,
        (
            SELECT MAX(ep.value.int_value)
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
        ) AS session_id,
        (
            SELECT COUNT(*)
            FROM UNNEST(event_params) AS ep
            WHERE ep.key = 'ga_session_id'
        ) AS session_key_count
    FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    WHERE _TABLE_SUFFIX BETWEEN '20201101' AND '20210131'
)
SELECT
    COUNT(*) AS total_events,
    COUNTIF(session_id IS NULL) AS missing_session_id,
    COUNTIF(session_key_count > 1) AS duplicate_session_parameters,
    COUNTIF(session_id <= 0) AS non_positive_session_ids,
    ROUND(COUNTIF(session_id IS NOT NULL) * 100.0 / COUNT(*), 2)
        AS session_id_completeness
FROM session_profile;
