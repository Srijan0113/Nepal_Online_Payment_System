-- 1. Same ticket-size labels as before, but the formula is written only once
WITH instrument_values AS (
    SELECT
        instrument,
        SUM(txn_amount_npr_million) * 1000000.0 / SUM(txn_count) AS avg_value_npr
    FROM payment_transactions
    GROUP BY instrument
)
SELECT
    instrument,
    ROUND(avg_value_npr) AS avg_value_rounded,
    CASE
        WHEN avg_value_npr >= 1000000 THEN 'Very high'
        WHEN avg_value_npr >= 50000 THEN 'High'
        WHEN avg_value_npr >= 5000 THEN 'Medium'
        ELSE 'Small'
    END AS ticket_size
FROM instrument_values
ORDER BY avg_value_npr DESC;


-- 2. Growth: last 12 months vs the 12 months before (two CTEs and a JOIN)
WITH last_12 AS (
    SELECT instrument, SUM(txn_count) AS total_count
    FROM payment_transactions
    WHERE period_end >= '2025-11-01'
    GROUP BY instrument
),
previous_12 AS (
    SELECT instrument, SUM(txn_count) AS total_count
    FROM payment_transactions
    WHERE period_end >= '2024-11-01'
      AND period_end < '2025-11-01'
    GROUP BY instrument
)
SELECT
    l.instrument,
    ROUND((p.total_count / 1000000.0)::numeric, 2) AS previous_million,
    ROUND((l.total_count / 1000000.0)::numeric, 2) AS last_million,
    ROUND(((l.total_count - p.total_count) * 100.0 / p.total_count)::numeric, 1) AS growth_pct
FROM last_12 AS l
JOIN previous_12 AS p
    ON l.instrument = p.instrument
ORDER BY growth_pct DESC;


-- 3. Instruments with more transactions than the average instrument (subquery)
WITH recent AS (
    SELECT instrument, SUM(txn_count) AS total_transactions
    FROM payment_transactions
    WHERE period_end >= '2025-11-01'
    GROUP BY instrument
)
SELECT
    instrument,
    total_transactions
FROM recent
WHERE total_transactions > (SELECT AVG(total_transactions) FROM recent)
ORDER BY total_transactions DESC;

-- what is the avg transaction count for the last 12 months?
WITH recent AS (
    SELECT instrument, SUM(txn_count) AS total_transactions
    FROM payment_transactions
    WHERE period_end >= '2025-11-01'
    GROUP BY instrument
)
Select round(avg(total_transactions),0) as avg_txn_count
from recent; 