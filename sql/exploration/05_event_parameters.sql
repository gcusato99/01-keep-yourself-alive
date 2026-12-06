-- Profile parameter keys and their populated value types for one day.
SELECT
    ep.key AS parameter_name,
    COUNT(*) AS occurrences,
    COUNT(ep.value.string_value) AS string_values,
    COUNT(ep.value.int_value) AS integer_values,
    COUNT(ep.value.double_value) AS double_values,
    COUNT(ep.value.float_value) AS float_values
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20210131`
CROSS JOIN UNNEST(event_params) AS ep
GROUP BY parameter_name
ORDER BY occurrences DESC;
