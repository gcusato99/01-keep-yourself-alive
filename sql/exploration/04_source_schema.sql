-- Inspect top-level columns and nested type definitions for one daily table.
SELECT column_name, data_type, is_nullable
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'events_20210131'
ORDER BY ordinal_position;
