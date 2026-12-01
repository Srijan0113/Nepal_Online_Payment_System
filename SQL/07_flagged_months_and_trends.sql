-- 1. IPS growth: all months vs without flagged months
WITH ips_periods AS (
    SELECT
        AVG(txn_count) FILTER (WHERE period_end >= '2025-11-01') AS last_all,
        AVG(txn_count) FILTER (WHERE period_end < '2025-11-01') AS previous_all,
        AVG(txn_count) FILTER (WHERE period_end >= '2025-11-01' AND is_flagged = FALSE) AS last_clean,
        AVG(txn_count) FILTER (WHERE period_end < '2025-11-01' AND is_flagged = FALSE) AS previous_clean
    FROM payment_transactions
    WHERE instrument = 'IPS'
      AND period_end >= '2024-11-01'
)
SELECT
    ROUND(((last_all / previous_all - 1) * 100)::numeric, 2) AS growth_all_months_pct,
    ROUND(((last_clean / previous_clean - 1) * 100)::numeric, 2) AS growth_without_flagged_pct
FROM ips_periods;


-- 2. Monthly total with a 3-month moving average and a running total
WITH monthly_total AS (
    SELECT
        period_end,
        SUM(txn_count) AS total_count
    FROM payment_transactions
    GROUP BY period_end
)
SELECT
    period_end,
    ROUND((total_count / 1000000.0)::numeric, 1) AS total_million,
    ROUND((AVG(total_count) OVER (
        ORDER BY period_end
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) / 1000000.0)::numeric, 1) AS moving_avg_3m_million,
    ROUND((SUM(total_count) OVER (ORDER BY period_end) / 1000000.0)::numeric, 0) AS running_total_million
FROM monthly_total
ORDER BY period_end;