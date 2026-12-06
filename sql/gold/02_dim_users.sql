-- One row per observed pseudonymous identifier, not necessarily a person.
-- First observed date is not necessarily the actual acquisition date.
CREATE OR REPLACE VIEW gold.dim_users AS
SELECT
    user_key,
    MIN(event_date) AS first_observed_date,
    MAX(event_date) AS last_observed_date
FROM silver.stg_events
WHERE user_key IS NOT NULL
GROUP BY user_key;
