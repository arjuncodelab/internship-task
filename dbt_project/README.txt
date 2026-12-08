MEA dbt project: task 2 (actual vs target) and task 3 (delivery checks)

Task 2
- stg_test_unit__actuals: reshapes one unit's table into unit, reporting_month,
  data_item, actual_value. Pilot source is the fake table test_unit_actuals.
- fct_unit_actuals_vs_target: LEFT JOIN from MEA targets to actuals. Outputs
  target, actual, status (hit or miss). A target with no actual is miss.
- Tests: not_null on key columns, status accepted values (warn), and
  tests/assert_no_negative_actuals.sql (fails on any negative actual).
- Checks: hand-verified one row; row count unchanged after repeated dbt run.

Task 3 (delivery checks, on the source mea.agreements)
- Freshness: warn after 25 hours, error after 49 hours, on ingested_at.
  Run: dbt source freshness --select source:mea
- Required fields (unit, reporting_month, data_item, owner, monthly_target):
  not null and not blank. Blank checks sit on the source because staging
  drops blank-unit rows.
- Allowed status (staging): draft, agreed, superseded. Severity warn.
- Target is a number (staging): monthly_target_value not null where
  monthly_target is filled in.
- No duplicates (staging): one row per unit, reporting_month, data_item.
- Failing rows are kept by store_failures in mea_dev_dbt_test__audit.
- Tests use dbt_utils and dbt_expectations (metaplane/dbt_expectations 0.10.10).

Testing (fake tables only)
- Clean table: all checks pass.
- Messy table: failures on the broken rows (blank row 1, status row 2,
  target row 3, duplicate rows 4 and 5, stale data for freshness).
- Each problem was fixed one at a time and its check passed afterwards.

Run order
1. bash setup_and_run.sh   (run from the pack folder, the one that contains dbt_project and ingestion)
2. bash scripts/fix_messy_one_at_a_time.sh   (optional, to show each fix)

Not covered
- Elementary alert (edr monitor to a webhook) is still open.
