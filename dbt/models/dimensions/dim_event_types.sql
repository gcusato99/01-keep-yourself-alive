-- One row per observed event name.
SELECT DISTINCT event_name
FROM {{ ref('stg_events') }}
WHERE event_name IS NOT NULL
