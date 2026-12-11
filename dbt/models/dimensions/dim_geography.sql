-- One row per distinct observed attribute combination; preserve NULLs.
WITH combinations AS (
    SELECT DISTINCT country, region, city
    FROM {{ ref('stg_events') }}
)
SELECT
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(country, region, city)))) AS geography_key,
    *
FROM combinations
