-- 1. Month-over-month change for ONE instrument, using LAG()
WITH monthly AS (
    SELECT
        period_end,
        txn_count,
        LAG(txn_count) OVER (ORDER BY period_end) AS previous_count
    FROM payment_transactions
    WHERE instrument = 'Mobile Banking'
)
SELECT
    period_end,
    txn_count,
    previous_count,
    ROUND(((txn_count - previous_count) * 100.0 / previous_count)::numeric, 1) AS mom_growth_pct
FROM monthly
ORDER BY period_end;

--Changing date format to DATE type for easier calculations and comparisons
---> Look at the current format
SELECT DISTINCT period_end
FROM payment_transactions
ORDER BY period_end
LIMIT 3;


---> Convert the text column to DATE
ALTER TABLE payment_transactions
ALTER COLUMN period_end TYPE DATE
USING TO_DATE(LEFT(period_end, 7), 'YYYY-MM');


---> Check the result
SELECT
    MIN(period_end) AS first_month,
    MAX(period_end) AS latest_month,
    COUNT(DISTINCT period_end) AS total_months
FROM payment_transactions;

-- 2. The 10 biggest monthly falls across ALL instruments
WITH monthly AS (
    SELECT
        instrument,
        period_end,
        txn_count,
        LAG(txn_count) OVER (PARTITION BY instrument ORDER BY period_end) AS previous_count,
        LAG(period_end) OVER (PARTITION BY instrument ORDER BY period_end) AS previous_month
    FROM payment_transactions
)
SELECT
    instrument,
    period_end,
    txn_count,
    previous_count,
    ROUND(((txn_count - previous_count) * 100.0 / previous_count)::numeric, 1) AS mom_growth_pct
FROM monthly
WHERE previous_month = period_end - INTERVAL '1 month'
ORDER BY mom_growth_pct
LIMIT 10;

-- 3. Top 5 instruments in each BS year, using RANK()
WITH yearly AS (
    SELECT
        bs_year,
        instrument,
        SUM(txn_count) * 1.0 / COUNT(*) AS avg_monthly_count
    FROM payment_transactions
    GROUP BY bs_year, instrument
),
ranked AS (
    SELECT
        bs_year,
        instrument,
        ROUND((avg_monthly_count / 1000000.0)::numeric, 2) AS avg_monthly_million,
        RANK() OVER (PARTITION BY bs_year ORDER BY avg_monthly_count DESC) AS rank_in_year
    FROM yearly
)
SELECT *
FROM ranked
WHERE rank_in_year <= 5
ORDER BY bs_year, rank_in_year;