-- BigQuery Standard SQL. Use an isolated sandbox. Creation fails if a table already exists.
CREATE SCHEMA IF NOT EXISTS finance_raw;
CREATE TABLE finance_raw.transactions AS
SELECT 'T1' transaction_id, 'P1' player_id, 'G1' game_id, 'web' platform,
 DATE '2026-01-12' transaction_date, 'EUR' currency, 100 amount, 'completed' status,
 TIMESTAMP '2026-01-12 10:00:00 UTC' updated_at, TIMESTAMP '2026-01-12 11:00:00 UTC' ingested_at;
CREATE TABLE finance_raw.refunds AS
SELECT 'R1' refund_id, 'T1' transaction_id, DATE '2026-02-02' refund_date, 'EUR' currency, 20 refund_amount
UNION ALL SELECT 'R2', 'T1', DATE '2026-02-02', 'EUR', 10;
CREATE TABLE finance_raw.exchange_rates AS
SELECT DATE '2026-01-12' rate_date, 'EUR' currency, NUMERIC '1.10' usd_rate
UNION ALL SELECT DATE '2026-02-02', 'EUR', NUMERIC '1.20';
CREATE TABLE finance_raw.settlements AS
SELECT 'S1' settlement_id, 'T1' transaction_id, 'EUR' currency, 99 gross_amount, 3 platform_fee, 96 net_payout, DATE '2026-01-14' settlement_date;
