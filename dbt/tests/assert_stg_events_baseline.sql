WITH validation AS (
    SELECT
        COUNT(*) AS total_events,
        COUNT(DISTINCT session_key) AS unique_sessions,
        COUNTIF(event_name = 'purchase') AS purchase_events
    FROM {{ ref('stg_events') }}
)

SELECT *
FROM validation
WHERE total_events != 4295584
   OR unique_sessions != 360129
   OR purchase_events != 5692