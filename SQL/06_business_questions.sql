-- 1. How did each instrument's market share change in one year? (Sep 2025 vs Sep 2026)
WITH monthly_share AS (
    SELECT
        period_end,
        instrument,
        txn_count * 100.0 / SUM(txn_count) OVER (PARTITION BY period_end) AS share_pct
    FROM payment_transactions
),
sep_2025 AS (
    SELECT instrument, share_pct
    FROM monthly_share
    WHERE period_end = '2025-09-01'
),
sep_2026 AS (
    SELECT instrument, share_pct
    FROM monthly_share
    WHERE period_end = '2026-09-01'
)
SELECT
    a.instrument,
    ROUND(a.share_pct::numeric, 2) AS share_sep_2025,
    ROUND(b.share_pct::numeric, 2) AS share_sep_2026,
    ROUND((b.share_pct - a.share_pct)::numeric, 2) AS change_in_points
FROM sep_2025 AS a
JOIN sep_2026 AS b
    ON a.instrument = b.instrument
ORDER BY change_in_points DESC;


-- 2. Category performance: share and growth (last 12 months vs the 12 months before)
WITH category_periods AS (
    SELECT
        category,
        SUM(CASE WHEN period_end >= '2025-11-01' THEN txn_count ELSE 0 END) AS last_12_count,
        SUM(CASE WHEN period_end < '2025-11-01' THEN txn_count ELSE 0 END) AS previous_12_count
    FROM payment_transactions
    WHERE period_end >= '2024-11-01'
    GROUP BY category
)
SELECT
    category,
    ROUND((last_12_count / 1000000.0)::numeric, 2) AS last_12_million,
    ROUND((last_12_count * 100.0 / SUM(last_12_count) OVER ())::numeric, 2) AS share_pct,
    ROUND(((last_12_count - previous_12_count) * 100.0 / previous_12_count)::numeric, 1) AS growth_pct
FROM category_periods
ORDER BY growth_pct DESC;


-- 3. Fastest-growing and declining instruments
WITH periods AS (
    SELECT
        instrument,
        SUM(CASE WHEN period_end >= '2025-11-01' THEN txn_count ELSE 0 END) AS last_12_count,
        SUM(CASE WHEN period_end < '2025-11-01' THEN txn_count ELSE 0 END) AS previous_12_count
    FROM payment_transactions
    WHERE period_end >= '2024-11-01'
    GROUP BY instrument
),
growth AS (
    SELECT
        instrument,
        (last_12_count - previous_12_count) * 100.0 / previous_12_count AS growth_pct
    FROM periods
)
SELECT
    RANK() OVER (ORDER BY growth_pct DESC) AS growth_rank,
    instrument,
    ROUND(growth_pct::numeric, 1) AS growth_pct,
    CASE
        WHEN growth_pct >= 25 THEN 'Fast growing'
        WHEN growth_pct >= 5 THEN 'Growing'
        WHEN growth_pct > -5 THEN 'Flat'
        ELSE 'Declining'
    END AS trend
FROM growth
ORDER BY growth_rank;