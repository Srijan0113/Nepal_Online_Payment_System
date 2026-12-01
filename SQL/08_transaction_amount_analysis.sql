-- 1. Count rank vs amount rank (last 12 months)
WITH recent AS (
    SELECT
        instrument,
        SUM(txn_count) AS total_count,
        SUM(txn_amount_npr_million) AS total_amount
    FROM payment_transactions
    WHERE period_end >= '2025-11-01'
    GROUP BY instrument
)
SELECT
    instrument,
    ROUND((total_count * 100.0 / SUM(total_count) OVER ())::numeric, 2) AS count_share_pct,
    RANK() OVER (ORDER BY total_count DESC) AS count_rank,
    ROUND((total_amount * 100.0 / SUM(total_amount) OVER ())::numeric, 2) AS amount_share_pct,
    RANK() OVER (ORDER BY total_amount DESC) AS amount_rank
FROM recent
ORDER BY amount_rank;


-- 2. Growth of count, amount and average value per transaction
--    (last 12 months vs the 12 months before)
WITH periods AS (
    SELECT
        instrument,
        SUM(CASE WHEN period_end >= '2025-11-01' THEN txn_count ELSE 0 END) AS last_count,
        SUM(CASE WHEN period_end < '2025-11-01' THEN txn_count ELSE 0 END) AS previous_count,
        SUM(CASE WHEN period_end >= '2025-11-01' THEN txn_amount_npr_million ELSE 0 END) AS last_amount,
        SUM(CASE WHEN period_end < '2025-11-01' THEN txn_amount_npr_million ELSE 0 END) AS previous_amount
    FROM payment_transactions
    WHERE period_end >= '2024-11-01'
    GROUP BY instrument
)
SELECT
    instrument,
    ROUND(((last_count - previous_count) * 100.0 / previous_count)::numeric, 1) AS count_growth_pct,
    ROUND(((last_amount - previous_amount) * 100.0 / previous_amount)::numeric, 1) AS amount_growth_pct,
    ROUND((((last_amount * 1.0 / last_count) / (previous_amount * 1.0 / previous_count) - 1) * 100)::numeric, 1) AS avg_value_growth_pct
FROM periods
ORDER BY amount_growth_pct DESC;


-- 3. The 5 biggest month-over-month rises in TOTAL transaction amount
WITH monthly_amount AS (
    SELECT
        period_end,
        SUM(txn_amount_npr_million) AS total_amount
    FROM payment_transactions
    GROUP BY period_end
),
with_previous AS (
    SELECT
        period_end,
        total_amount,
        LAG(total_amount) OVER (ORDER BY period_end) AS previous_amount
    FROM monthly_amount
)
SELECT
    period_end,
    total_amount,
    previous_amount,
    ROUND(((total_amount - previous_amount) * 100.0 / previous_amount)::numeric, 2) AS mom_growth_pct
FROM with_previous
WHERE previous_amount IS NOT NULL
ORDER BY mom_growth_pct DESC
LIMIT 5;