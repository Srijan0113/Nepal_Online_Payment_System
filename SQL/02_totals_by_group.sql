-- 1. Total transactions and amount for each instrument (all 40 months)
SELECT
    instrument,
    SUM(txn_count) AS total_transactions,
    SUM(txn_amount_npr_million) AS total_amount_npr_million
FROM payment_transactions
GROUP BY instrument
ORDER BY total_transactions DESC;

--2 How many months did each instrument report?
Select
     instrument,
     Count(*) AS months_reported
From payment_transactions
group by instrument
order by months_reported desc;

-- 3. Totals for each category
Select
    category,
    COUNT(DISTINCT instrument) AS instruments,
    SUM(txn_count) AS total_transactions,
    SUM(txn_amount_npr_million) AS total_amount_npr_million
    FROM payment_transactions
GROUP BY category
ORDER BY total_transactions DESC;

-- 4. Totals for each Nepali (BS) year, with the number of months
Select
    bs_year,
    Count(DISTINCT period_end) as months_reported,
    SUM(txn_count) AS total_transactions,
    SUM(txn_amount_npr_million) AS total_amount_npr_million
FROM payment_transactions
GROUP BY bs_year
ORDER BY bs_year;


