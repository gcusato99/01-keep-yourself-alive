-- One row per observed pseudonymous identifier, not necessarily a person.
-- First observed date is not necessarily the actual acquisition date.
SELECT
    user_key,
    MIN(event_date) AS first_observed_date,
    MAX(event_date) AS last_observed_date
FROM {{ ref('stg_events') }}
WHERE user_key IS NOT NULL
GROUP BY user_key
