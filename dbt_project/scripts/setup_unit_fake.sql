CREATE TABLE IF NOT EXISTS mea_agreement.test_unit_actuals (
    unit String,
    month String,
    item String,
    achieved String
)
ENGINE = MergeTree
ORDER BY unit;

TRUNCATE TABLE mea_agreement.test_unit_actuals;

INSERT INTO mea_agreement.test_unit_actuals VALUES
    ('Finance', '2026-03-01', 'Station', '120'),
    ('Finance', '2026-04-01', 'Station', '80'),
    ('HR', '2026-03-01', 'Station', '50');
