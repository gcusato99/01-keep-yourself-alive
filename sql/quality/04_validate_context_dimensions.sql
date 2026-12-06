-- Validate key uniqueness and non-null keys. Counts are not yet established.
SELECT 'dim_devices' AS dimension_name,
    COUNT(*) AS row_count,
    COUNT(DISTINCT device_key) AS distinct_keys,
    COUNTIF(device_key IS NULL) AS null_keys
FROM gold.dim_devices
UNION ALL
SELECT 'dim_geography', COUNT(*), COUNT(DISTINCT geography_key), COUNTIF(geography_key IS NULL)
FROM gold.dim_geography
UNION ALL
SELECT 'dim_traffic_source', COUNT(*), COUNT(DISTINCT traffic_source_key), COUNTIF(traffic_source_key IS NULL)
FROM gold.dim_traffic_source;
