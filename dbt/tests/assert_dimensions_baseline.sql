WITH validation AS (

    SELECT
        'dim_date' AS model,
        COUNT(*) AS actual_rows,
        92 AS expected_rows
    FROM {{ ref('dim_date') }}

    UNION ALL

    SELECT 'dim_users', COUNT(*), 270154
    FROM {{ ref('dim_users') }}

    UNION ALL

    SELECT 'dim_event_types', COUNT(*), 17
    FROM {{ ref('dim_event_types') }}

    UNION ALL

    SELECT 'dim_devices', COUNT(*), 49
    FROM {{ ref('dim_devices') }}

    UNION ALL

    SELECT 'dim_geography', COUNT(*), 973
    FROM {{ ref('dim_geography') }}

    UNION ALL

    SELECT 'dim_traffic_source', COUNT(*), 15
    FROM {{ ref('dim_traffic_source') }}

)

SELECT *
FROM validation
WHERE actual_rows != expected_rows