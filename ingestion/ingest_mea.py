import os
import requests
import clickhouse_connect
from dotenv import load_dotenv
from faker import Faker

load_dotenv()

BASEROW_URL = (
    "https://b4s3r0w.acm.acumen-strategy.com/api/database/rows/table/2649/"
    "?user_field_names=true&size=200"
)

COLUMNS = [
    "baserow_row_id", "unit", "reporting_month", "data_item", "owner",
    "monthly_target", "data_source", "submission_frequency",
    "agreement_status", "agreed_by", "agreed_date",
]

CREATE_DB = "CREATE DATABASE IF NOT EXISTS mea_agreement"

CREATE_TABLE = """
CREATE TABLE IF NOT EXISTS mea_agreement.agreements (
    baserow_row_id       UInt32,
    unit                 String,
    reporting_month      String,
    data_item            String,
    owner                String,
    monthly_target       String,
    data_source          String,
    submission_frequency String,
    agreement_status     String,
    agreed_by            String,
    agreed_date          String,
    ingested_at          DateTime DEFAULT now()
)
ENGINE = MergeTree
ORDER BY (unit, reporting_month)
"""

fake = Faker()


def make_fake_row(row_id):
    status = fake.random_element(["Agreed", "Pending", "Rejected"])
    return {
        "baserow_row_id": row_id,
        "unit": fake.random_element(["Finance", "Operations", "HR", "IT", "Sales"]),
        "reporting_month": fake.date_this_decade().replace(day=1).isoformat(),
        "data_item": fake.word().title(),
        "owner": fake.name(),
        "monthly_target": str(fake.random_int(100, 10000)),
        "data_source": fake.random_element(["ERP", "CRM", "Spreadsheet", "Survey"]),
        "submission_frequency": fake.random_element(["Monthly", "Quarterly", "Annually"]),
        "agreement_status": status,
        "agreed_by": fake.name() if status == "Agreed" else "",
        "agreed_date": fake.date_this_year().isoformat() if status == "Agreed" else "",
    }


def fetch_baserow_rows():
    token = os.getenv("BASEROW_TOKEN")
    if not token:
        print("BASEROW_TOKEN is not set. Nothing fetched.")
        return []

    headers = {"Authorization": f"Token {token}"}
    all_rows = []
    url = BASEROW_URL

    try:
        while url:
            response = requests.get(url, headers=headers, timeout=30)
            if response.status_code != 200:
                print(f"Baserow request failed: status {response.status_code}")
                print(response.text)
                return []
            data = response.json()
            all_rows.extend(data.get("results", []))
            url = data.get("next")
    except requests.RequestException as error:
        print(f"Could not reach Baserow: {error}")
        return []

    print(f"Fetched {len(all_rows)} rows from Baserow")
    return all_rows


def to_table_row(baserow_row):
    row = {"baserow_row_id": baserow_row["id"]}
    for col in COLUMNS[1:]:
        row[col] = str(baserow_row.get(col) or "")
    return row


def load_rows(client, rows):
    client.command(CREATE_DB)
    client.command(CREATE_TABLE)
    client.command("TRUNCATE TABLE mea_agreement.agreements")

    data = [[row[col] for col in COLUMNS] for row in rows]
    client.insert("mea_agreement.agreements", data, column_names=COLUMNS)
    print(f"Loaded {len(data)} rows")


def main():
    source = os.getenv("DATA_SOURCE", "fake")

    if source == "baserow":
        rows = [to_table_row(r) for r in fetch_baserow_rows()]
    elif source == "fake":
        rows = [make_fake_row(i) for i in range(1, 6)]
    else:
        print(f"Unknown DATA_SOURCE '{source}'. Use 'fake' or 'baserow'.")
        return

    if not rows:
        print("No rows to load. Table left unchanged.")
        return

    client = clickhouse_connect.get_client(
        host=os.getenv("CLICKHOUSE_HOST", "localhost"),
        port=8123,
        username=os.getenv("CLICKHOUSE_USER", "default"),
        password=os.getenv("CLICKHOUSE_PASSWORD"),
    )
    load_rows(client, rows)


if __name__ == "__main__":
    main()
