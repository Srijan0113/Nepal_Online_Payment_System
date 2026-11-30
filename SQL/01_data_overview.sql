-- 1. Total number of records
SELECT COUNT(*) AS total_records
FROM payment_transactions;


-- 2. Number of unique payment instruments
SELECT COUNT(DISTINCT instrument) AS total_instruments
FROM payment_transactions;


-- 3. Monthly coverage
SELECT
    MIN(period_end) AS first_month,
    MAX(period_end) AS latest_month,
    COUNT(DISTINCT period_end) AS total_months
FROM payment_transactions;


-- 4. Available payment instruments
SELECT DISTINCT instrument
FROM payment_transactions
ORDER BY instrument;