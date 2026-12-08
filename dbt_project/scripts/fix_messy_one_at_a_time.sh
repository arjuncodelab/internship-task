#!/usr/bin/env bash
# Fixes the messy table one problem at a time, re-running the checks after each fix.
# Run from the dbt_project folder:  bash scripts/fix_messy_one_at_a_time.sh
# Expect: after each fix, the test for that problem passes. Other failures remain until fixed.

PW="${CLICKHOUSE_PASSWORD:-localtest123}"
export CLICKHOUSE_PASSWORD="$PW"
DOCKER_CMD="${DOCKER_CMD:-docker}"
source "$HOME/dbt-venv/bin/activate"

check() {
    dbt build --select stg_mea__agreements --vars "{mea_table: agreements_messy}"
    dbt test --select source:mea --vars "{mea_table: agreements_messy}"
    dbt source freshness --select source:mea --vars "{mea_table: agreements_messy}"
}

fix() {
    echo; echo "----- FIX: $1 -----"
    $DOCKER_CMD exec -i clickhouse clickhouse-client --password "$PW" --query "$2" || exit 1
    check
}

fix "blank row (row 1) now has values" \
  "ALTER TABLE mea_agreement.agreements_messy UPDATE unit='Test Team', reporting_month='2026-03-01', data_item='Survey', owner='Test Owner', monthly_target='10' WHERE baserow_row_id = 1 SETTINGS mutations_sync = 1"

fix "status 'agree' (row 2) changed to 'agreed'" \
  "ALTER TABLE mea_agreement.agreements_messy UPDATE agreement_status='agreed' WHERE baserow_row_id = 2 SETTINGS mutations_sync = 1"

fix "target 'forty' (row 3) changed to 120" \
  "ALTER TABLE mea_agreement.agreements_messy UPDATE monthly_target='120' WHERE baserow_row_id = 3 SETTINGS mutations_sync = 1"

fix "duplicate (row 5) given a different data item" \
  "ALTER TABLE mea_agreement.agreements_messy UPDATE data_item='Calls' WHERE baserow_row_id = 5 SETTINGS mutations_sync = 1"

fix "freshness: all rows reloaded with a current ingested_at" \
  "ALTER TABLE mea_agreement.agreements_messy UPDATE ingested_at = now() WHERE 1 SETTINGS mutations_sync = 1"

echo; echo "Done. Every fixed problem should now show PASS on its own test line."
