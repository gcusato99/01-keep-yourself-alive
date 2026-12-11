-- One row per distinct observed attribute combination; preserve NULLs.
WITH combinations AS (
    SELECT DISTINCT acquisition_source, acquisition_medium, acquisition_campaign
    FROM {{ ref('stg_events') }}
)
SELECT
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(acquisition_source, acquisition_medium, acquisition_campaign)))) AS traffic_source_key,
    *
FROM combinations
