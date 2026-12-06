-- One row per observed user-session combination.
-- Context and reporting date are taken from the first observed event.
CREATE OR REPLACE VIEW gold.fact_sessions AS
WITH grouped AS (
    SELECT
        session_key,
        user_key,
        session_id,
        ARRAY_AGG(
            STRUCT(date_key, device_key, geography_key, traffic_source_key)
            ORDER BY event_time, event_key LIMIT 1
        )[OFFSET(0)] AS first_event,
        MIN(event_time) AS session_start_time,
        MAX(event_time) AS session_end_time,
        SUM(event_count) AS event_count,
        COUNTIF(event_name = 'session_start') AS session_start_events,
        COUNTIF(event_name = 'purchase') AS purchase_event_count
    FROM gold.fact_events
    GROUP BY session_key, user_key, session_id
)
SELECT
    session_key, user_key, session_id,
    first_event.*,
    session_start_time, session_end_time,
    TIMESTAMP_DIFF(session_end_time, session_start_time, MICROSECOND)
        / 1000000.0 AS observed_duration_seconds,
    event_count, session_start_events, purchase_event_count,
    purchase_event_count > 0 AS has_purchase,
    session_start_events = 0 AS missing_session_start,
    session_start_events > 1 AS multiple_session_starts
FROM grouped;
