WITH events AS (
    SELECT
        COUNT(*) AS event_rows,
        SUM(event_count) AS represented_events,
        COUNTIF(event_name = 'purchase') AS purchase_events
    FROM {{ ref('fact_events') }}
),

sessions AS (
    SELECT
        COUNT(*) AS session_rows,
        SUM(event_count) AS represented_session_events,
        SUM(purchase_event_count) AS session_purchase_events,
        COUNTIF(has_purchase) AS converting_sessions,
        COUNTIF(observed_duration_seconds < 0) AS invalid_durations
    FROM {{ ref('fact_sessions') }}
)

SELECT *
FROM events
CROSS JOIN sessions
WHERE event_rows != 4295584
   OR represented_events IS DISTINCT FROM 4295584
   OR purchase_events != 5692
   OR session_rows != 360129
   OR represented_session_events IS DISTINCT FROM 4295584
   OR session_purchase_events IS DISTINCT FROM 5692
   OR converting_sessions != 4848
   OR invalid_durations != 0