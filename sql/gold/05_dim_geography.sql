-- One row per distinct observed attribute combination; preserve NULLs.
CREATE OR REPLACE VIEW gold.dim_geography AS
WITH combinations AS (
    SELECT DISTINCT country, region, city
    FROM silver.stg_events
)
SELECT
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(country, region, city)))) AS geography_key,
    *
FROM combinations;
