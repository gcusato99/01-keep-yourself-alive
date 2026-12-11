-- One row per distinct observed attribute combination; preserve NULLs.
WITH combinations AS (
    SELECT DISTINCT device_type, operating_system, browser
    FROM {{ ref('stg_events') }}
)
SELECT
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(device_type, operating_system, browser)))) AS device_key,
    *
FROM combinations
