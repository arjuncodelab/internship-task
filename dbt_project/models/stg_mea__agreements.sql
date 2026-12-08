WITH src AS (
    SELECT * FROM {{ source('mea', 'agreements') }}
),
cleaned AS (
    SELECT
        trim(unit)                                           AS unit,
        toStartOfMonth(toDateOrNull(trim(reporting_month)))  AS reporting_month,
        trim(data_item)                                      AS data_item,
        lower(trim(owner))                                   AS owner,
        trim(monthly_target)                                 AS monthly_target,
        toFloat64OrNull(trim(monthly_target))                AS monthly_target_value,
        lower(trim(agreement_status))                        AS agreement_status,
        baserow_row_id,
        ingested_at
    FROM src
    WHERE trim(unit) != ''
)
SELECT * FROM cleaned
