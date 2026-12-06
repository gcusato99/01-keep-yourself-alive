-- One row per distinct observed attribute combination; preserve NULLs.
CREATE OR REPLACE VIEW gold.dim_traffic_source AS
WITH combinations AS (
    SELECT DISTINCT acquisition_source, acquisition_medium, acquisition_campaign
    FROM silver.stg_events
)
SELECT
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(acquisition_source, acquisition_medium, acquisition_campaign)))) AS traffic_source_key,
    *
FROM combinations;
