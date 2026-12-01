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