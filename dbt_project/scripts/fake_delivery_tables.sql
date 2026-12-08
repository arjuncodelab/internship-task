CREATE DATABASE IF NOT EXISTS mea_agreement;

CREATE TABLE IF NOT EXISTS mea_agreement.agreements_clean AS mea_agreement.agreements;
TRUNCATE TABLE mea_agreement.agreements_clean;
INSERT INTO mea_agreement.agreements_clean
    (baserow_row_id, unit, reporting_month, data_item, owner, monthly_target, data_source, submission_frequency, agreement_status, agreed_by, agreed_date, ingested_at)
VALUES
(1, 'Finance', '2026-03-01', 'Station', 'Anna Lin', '120', 'ERP', 'Monthly', 'agreed', 'Marc Edwards', '2026-02-23', now()),
(2, 'Finance', '2026-04-01', 'Station', 'Anna Lin', '120', 'ERP', 'Monthly', 'draft', '', '', now()),
(3, 'HR', '2026-03-01', 'Survey', 'Ben Ortiz', '50', 'Survey', 'Quarterly', 'agreed', 'Ben Ortiz', '2026-02-20', now()),
(4, 'IT', '2026-03-01', 'Tickets', 'Chen Wei', '300', 'CRM', 'Annually', 'superseded', 'Chen Wei', '2026-01-15', now()),
(5, 'Sales', '2026-03-01', 'Calls', 'Dana Park', '80', 'Spreadsheet', 'Monthly', 'draft', '', '', now());

CREATE TABLE IF NOT EXISTS mea_agreement.agreements_messy AS mea_agreement.agreements;
TRUNCATE TABLE mea_agreement.agreements_messy;
INSERT INTO mea_agreement.agreements_messy
    (baserow_row_id, unit, reporting_month, data_item, owner, monthly_target, data_source, submission_frequency, agreement_status, agreed_by, agreed_date, ingested_at)
VALUES
(1, '', '', '', '', '', '', '', '', '', '', now() - toIntervalDay(3)),
(2, 'Finance', '2026-03-01', 'Station', 'Anna Lin', '120', 'ERP', 'Monthly', 'agree', 'Marc Edwards', '2026-02-23', now() - toIntervalDay(3)),
(3, 'Finance', '2026-04-01', 'Station', 'Anna Lin', 'forty', 'ERP', 'Monthly', 'agreed', 'Marc Edwards', '2026-02-23', now() - toIntervalDay(3)),
(4, 'HR', '2026-03-01', 'Survey', 'Ben Ortiz', '50', 'Survey', 'Quarterly', 'agreed', 'Ben Ortiz', '2026-02-20', now() - toIntervalDay(3)),
(5, 'HR', '2026-03-01', 'Survey', 'Ben Ortiz', '50', 'Survey', 'Quarterly', 'agreed', 'Ben Ortiz', '2026-02-20', now() - toIntervalDay(3));
