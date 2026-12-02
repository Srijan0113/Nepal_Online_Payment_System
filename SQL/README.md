# SQL Analysis: Nepal Online Payment System

Business questions about Nepal's monthly payment system statistics (July 2023 to October 2026), answered with **PostgreSQL**. The queries go from basic to advanced and use both **transaction count** and **transaction amount**.

The SQL work does not simply repeat the Python notebooks. Each file introduces a SQL skill (grouping, CTEs, window functions, ranking, time comparisons) and applies it to a business question. Where the same question was answered in Python, the results were cross-checked.

---

## Data

**Table:** `payment_transactions` (645 rows, one row per payment instrument per month), loaded from `Data/Cleaned/Nepal_Online_Payment_System.csv`.

| Column | Description |
|---|---|
| `period_end` | Reporting month (first day of the month, Jul 2023 to Oct 2026) |
| `bs_year`, `bs_month` | Nepali (Bikram Sambat) year and month |
| `fiscal_year_bs` | Nepali fiscal year |
| `instrument` | Payment instrument (17 in total) |
| `category` | Instrument group (10 categories) |
| `txn_count` | Number of transactions in the month |
| `txn_amount_npr_million` | Transaction amount in NPR million |
| `avg_txn_value_npr` | Average value per transaction in NPR |
| `is_flagged`, `flag_reason` | Data quality flag and its reason (12 rows flagged) |

---

## Setup

1. Create a PostgreSQL database and load the cleaned CSV into a table named `payment_transactions` (for example with the import tool in pgAdmin or `\copy`).
2. If `period_end` was loaded as text, convert it to a real date. Text dates cannot be used for date arithmetic and can silently break date filters.

```sql
ALTER TABLE payment_transactions
ALTER COLUMN period_end TYPE DATE
USING TO_DATE(LEFT(period_end, 7), 'YYYY-MM');
```

3. Run the files in order. The "last 12 months" filters use `period_end >= '2025-11-01'` (Nov 2025 to Oct 2026), and the "previous 12 months" are Nov 2024 to Oct 2025.

---

## Files

| File | Business question | SQL skills |
|---|---|---|
| `01_data_overview.sql` | How much data is there? Which instruments and months are covered? | `COUNT`, `DISTINCT`, `MIN`, `MAX` |
| `02_totals_by_group.sql` | What are the totals by instrument, category and BS year? How many months does each instrument report? | `GROUP BY`, `SUM`, `ORDER BY` |
| `03_filtering_and_top_n.sql` | Which are the top 5 by volume and value? Which instruments have missing months? Which rows are flagged? | `WHERE`, `HAVING`, `LIMIT`, `CASE WHEN` |
| `04_ctes_and_subqueries.sql` | How did each instrument grow (last 12 vs previous 12 months)? Which are above average? | CTEs, `JOIN`, subqueries |
| `05_window_functions.sql` | What is the month-over-month change? What are the biggest falls? Who is top 5 each year? | `LAG()`, `RANK()`, `PARTITION BY` |
| `06_business_questions.sql` | How did market share change? How do categories perform? Which instruments grow fastest or decline? | `SUM() OVER`, conditional aggregation, `RANK()` |
| `07_flagged_months_and_trends.sql` | How much do flagged months change IPS growth? What is the smoothed trend? | `FILTER`, moving average, running total |
| `08_transaction_amount_analysis.sql` | How do volume rank and value rank differ? Is growth from more transactions or bigger ones? | window functions on amount, `LAG()` |

---

## What the analysis shows

- **Data:** 645 records, 17 instruments and 40 months. 14 instruments report in every month, while Faster Payment Systems (31 months), Other Retail Payments (29) and Cross Border QR Acquiring (25) have gaps.
- **Volume rank vs value rank:** Mobile Banking is first by count but third by amount. RTGS is first by amount (about 73% of the total) but near the bottom by count.
- **Growth (last 12 months vs the 12 before):** QR-Based Payments +82.6%, Wallet +34.4%, Mobile Banking +28.3%. By category, Wallet & QR +57.3%, while Cards (-9.6%), Cash (-9.1%) and Merchant & e-commerce (-15.3%) shrink.
- **Flagged months:** with the `FILTER` clause, IPS growth is +15.45% using all months but -8.94% without the flagged spike months, so the apparent growth is mostly spikes.
- **Value per transaction:** comparing growth of count, amount and average value shows whether growth comes from more transactions or bigger ones (for example RTGS: about +2% count and +14% amount).
- **Total amount:** the largest month-over-month rise in total amount is +72.78% (Jul 2024), driven by RTGS.

---

## SQL lessons from this project

- **Text dates break date logic.** A text `period_end` fails on date arithmetic and can silently drop a month in filters like `>= '2025-11-01'`. Convert it to `DATE` first.
- **`LAG()` looks at the previous row, not the previous month.** Instruments with gaps need a check that the previous row is exactly one month earlier.
- **Window functions cannot be filtered in the same query's `WHERE`.** Put them in a CTE and filter in the outer query.
- **Uneven coverage distorts totals.** SQL adds up whatever rows exist, so a total jumps when an instrument starts or stops reporting.
- **Amount is dominated by one instrument.** RTGS holds about 73% of the value, so rankings and totals of amount need to be read with and without RTGS.

---

## How to run

1. Complete the setup above.
2. Open the files in VS Code (or pgAdmin) and run the queries one at a time, in file order.
3. Each file has comments explaining what the query does.

**Tools:** PostgreSQL, VS Code.