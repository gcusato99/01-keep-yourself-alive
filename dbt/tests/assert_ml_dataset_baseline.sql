WITH classified AS (

    SELECT
        *,
        CASE
            WHEN TIMESTAMP_ADD(
                prediction_time, INTERVAL 24 HOUR
            ) < TIMESTAMP '2021-01-01 00:00:00+00'
                THEN 'train'

            WHEN session_start_time >=
                TIMESTAMP '2021-01-01 00:00:00+00'
                THEN 'test'

            ELSE 'excluded_boundary'
        END AS dataset_split

    FROM {{ ref('ml_purchase_propensity') }}

),

validation AS (

    SELECT
        COUNT(*) AS total_sessions,

        COUNT(DISTINCT session_key)
            AS unique_sessions,

        SUM(target_purchase)
            AS positive_samples,

        COUNTIF(dataset_split = 'train')
            AS training_sessions,

        COUNTIF(dataset_split = 'test')
            AS testing_sessions,

        COUNTIF(dataset_split = 'excluded_boundary')
            AS excluded_sessions,

        COUNTIF(
            dataset_split = 'train'
            AND target_purchase = 1
        ) AS training_positives,

        COUNTIF(
            dataset_split = 'test'
            AND target_purchase = 1
        ) AS testing_positives

    FROM classified

)

SELECT *
FROM validation

WHERE total_sessions != 20077
   OR unique_sessions != 20077
   OR positive_samples != 2070
   OR training_sessions != 11757
   OR testing_sessions != 8164
   OR excluded_sessions != 156
   OR training_positives != 1355
   OR testing_positives != 700