MEA ingestion script

What it does:
Reads every row of the MEA table from Baserow (all pages), creates the
mea_agreement database and agreements table if missing, empties the
table, and loads the fresh rows. Re-runs give the same row count.

Variables (see .env.example):
BASEROW_TOKEN, CLICKHOUSE_HOST, CLICKHOUSE_USER, CLICKHOUSE_PASSWORD
DATA_SOURCE = baserow (real run) or fake (test rows)

Run:
DATA_SOURCE=baserow python3 ingest_mea.py

If the Baserow call fails, the script prints the reason and leaves the
table unchanged.

Tested (local ClickHouse in Docker, fake rows only):
1. DATA_SOURCE=fake: loaded 5 rows; a second run still gave 5.
2. No token: stopped with a clear message; table unchanged.
3. Invalid token: Baserow returned an error; stopped; table unchanged.
