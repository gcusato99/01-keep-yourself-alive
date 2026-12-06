-- One row per distinct observed attribute combination; preserve NULLs.
CREATE OR REPLACE VIEW gold.dim_devices AS
WITH combinations AS (
    SELECT DISTINCT device_type, operating_system, browser
    FROM silver.stg_events
)
SELECT
    TO_HEX(SHA256(TO_JSON_STRING(STRUCT(device_type, operating_system, browser)))) AS device_key,
    *
FROM combinations;
