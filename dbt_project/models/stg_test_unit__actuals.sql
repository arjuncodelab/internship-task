SELECT
    unit,
    month AS reporting_month,
    item AS data_item,
    toFloat64(achieved) AS actual_value
FROM {{ source('unit_fake', 'test_unit_actuals') }}
