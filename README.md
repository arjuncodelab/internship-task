# MEA DELIVERY PIPELINE: HANDOVER

## Purpose
Loads MEA agreement rows into ClickHouse, compares each unit's actuals with its MEA target, checks the data before anyone reads it, and sends an alert to a chat webhook when a check fails.

### Tested on
- Ubuntu-based Pop!_OS, Python 3.12
- ClickHouse 26.x in Docker (clickhouse/clickhouse-server)
- dbt-core 1.10.23, dbt-clickhouse 1.10.4
- Elementary (elementary-data) 0.26.1
- All testing used fake data on a local ClickHouse. No production data
  or credentials were used.

### Folder layout
 ``` 
  ingestion/            Task 1: ingest_mea.py loads the MEA table
  dbt_project/          Tasks 2 to 4: dbt models, tests, alert setup
    models/             sources.yml, staging, comparison models, schema files
    tests/              assert_no_negative_actuals.sql
    scripts/            fake data for testing, fix-one-at-a-time helper
    packages.yml        dbt_utils, dbt_expectations, Elementary
  setup_and_run.sh      one-command setup and test run
```

### Task 1: Ingestion (ingest_mea.py)
- Reads every row from Baserow (table 2649, database 695), following
  every page. Keeps all columns as text. Adds baserow_row_id and
  ingested_at.
- Creates mea_agreement.agreements if missing, empties it, then loads.
  Re-runs give the same row count.
- Reads BASEROW_TOKEN and ClickHouse settings from environment variables.
  No secret is written in any file.
- Run: DATA_SOURCE=baserow python3 ingest_mea.py

### Task 2: Actual vs target
- stg_test_unit__actuals: reshapes one unit's table into unit,
  reporting_month, data_item, actual_value.
- fct_unit_actuals_vs_target: left-joins MEA targets to actuals and
  returns hit or miss. A target with no actual is marked miss.
- Tests: not_null on key columns; status must be hit or miss (warn);
  no negative actuals.
- Checked: one row worked out by hand; row count unchanged after
  repeated dbt run.

### Task 3: Delivery checks (on mea.agreements, staging on stg_mea__agreements)
- Freshness: warn after 25 hours, error after 49 hours (ingested_at).
- Required fields (unit, reporting_month, data_item, owner, monthly_target):
  not null and not blank. Checked on the source, because staging drops
  rows with a blank unit.
- Allowed status (draft, agreed, superseded): severity warn.
- Target is a number: monthly_target_value is not null wherever
  monthly_target is filled in.
- No duplicates: one row per unit, reporting_month, data_item.
- Failing rows are kept in mea_dev_dbt_test__audit (store_failures).

### Task 4: Alert (Elementary + edr monitor)
- dbt test records failures in Elementary's tables.
- edr monitor reads them and posts to the webhook in
  SLACK_WEBHOOK_URL (a Slack-style incoming webhook, which Mattermost
  accepts). The URL is set in the environment, never in a file.

### Run order
1. Set up and run everything:
     ```
     cd ~/Downloads/Coding
     bash setup_and_run.sh
     ```
2. Fake-data alert test (in dbt_project):
   ```
     export CLICKHOUSE_PASSWORD=<password>
     export SLACK_WEBHOOK_URL="<your webhook URL>"
     dbt test --select stg_mea__agreements --vars "{mea_table: agreements_messy}"
     edr monitor --slack-webhook "$SLACK_WEBHOOK_URL"
   ```
3. Optional: fix the messy table one problem at a time:
     bash scripts/fix_messy_one_at_a_time.sh

### Expected results
- Task 2: all models build; all tests pass.
- Delivery checks, clean table: every check passes.
- Delivery checks, messy table: freshness error; blank-value error on
  row 1; status warn on row 2; target error on row 3; duplicate error
  on rows 4 and 5.
- Alert: edr monitor reports the failed tests and posts them to the
  webhook. The post names the failing test.

### Known limitations
- The Elementary hook can print "Cannot set database mea_dev" if it
  runs under a different dbt version. Run everything from the
  ~/dbt-venv environment (activate it first) so dbt-core 1.10 is used.# internship-task
  - dbt-core 1.10 is marked deprecated by dbt Labs. The pipeline works on
  it, but plan an upgrade with the matching dbt-clickhouse and Elementary
  versions.
- The Baserow call was not run against the real API, because no token
  was provided. It was tested with fake rows and with the no-token and
  bad-token error paths.
- Freshness runs with dbt source freshness, not dbt build.
- The ClickHouse password in the examples is for a local test container.
  Use the real credentials in production.
