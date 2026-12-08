SELECT *
FROM {{ ref('stg_test_unit__actuals') }}
WHERE actual_value < 0
