-- 1. Top 5 instruments by transaction count, last 12 months
Select
    instrument,
    Sum(txn_count) as total_txn_count
From payment_transactions
Where period_end >= '2025-11-01'
Group by instrument
order by total_txn_count desc
Limit 5;

-- 2. Top 5 instruments by transaction amount, last 12 months
SELECT
    instrument,
    SUM(txn_amount_npr_million) AS total_amount_npr_million
FROM payment_transactions
WHERE period_end >= '2025-11-01'
GROUP BY instrument
ORDER BY total_amount_npr_million DESC
LIMIT 5;

-- 3. Instruments that did NOT report in all 40 months
Select instrument,
    count(*) as months_reported
From payment_transactions
group by instrument
having count(*) < 40
order by months_reported desc;

-- 4. All flagged rows
Select 
      instrument,
      period_end,
      flag_reason
From payment_transactions
where is_flagged=True
order by period_end,instrument;

-- 5. Label each instrument by its average transaction value
SELECT
    instrument,
    ROUND(SUM(txn_amount_npr_million) * 1000000.0 / SUM(txn_count)) AS avg_value_npr,
    CASE
        WHEN SUM(txn_amount_npr_million) * 1000000.0 / SUM(txn_count) >= 1000000 THEN 'Very high'
        WHEN SUM(txn_amount_npr_million) * 1000000.0 / SUM(txn_count) >= 50000 THEN 'High'
        WHEN SUM(txn_amount_npr_million) * 1000000.0 / SUM(txn_count) >= 5000 THEN 'Medium'
        ELSE 'Small'
    END AS ticket_size
FROM payment_transactions
GROUP BY instrument
ORDER BY avg_value_npr DESC;




