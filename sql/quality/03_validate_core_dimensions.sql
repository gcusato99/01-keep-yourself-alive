-- Expected counts from M02: 92 calendar days, 270154 user IDs, 17 event names.
SELECT 'dim_date' AS dimension_name,
    COUNT(*) AS row_count,
    COUNT(DISTINCT date_key) AS distinct_keys,
    COUNTIF(date_key IS NULL) AS null_keys
FROM gold.dim_date
UNION ALL
SELECT 'dim_users', COUNT(*), COUNT(DISTINCT user_key), COUNTIF(user_key IS NULL)
FROM gold.dim_users
UNION ALL
SELECT 'dim_event_types', COUNT(*), COUNT(DISTINCT event_name), COUNTIF(event_name IS NULL)
FROM gold.dim_event_types;
