# Nepal Online Payment System Analysis

An analysis of Nepal's monthly payment system statistics (July 2023 to October 2026), covering 17 payment instruments across 10 categories. The project looks at how payment activity is growing, which instruments matter most by volume and by value, which ones are growing or declining, and how reliable the data is.

The same data is analysed in three tools, each with its own README:

| Part | Tool | What it covers | Details |
|---|---|---|---|
| **Python** | pandas, matplotlib, Jupyter | Data checks, trends, seasonality, instrument performance | [Python/README.md](Python/README.md) |
| **SQL** | PostgreSQL | Business questions from basic grouping to window functions | [SQL/README.md](SQL/README.md) |
| **Power BI** | Power Query, DAX | A 5-page interactive dashboard | [PowerBI/README.md](PowerBI/README.md) |

All three use the same definitions. "Last 12 months" means Nov 2025 to Oct 2026, and it is compared with the previous 12 months (Nov 2024 to Oct 2025).

## Dashboard preview

### Overview
![Overview](/Power%20Bi/images/01_overview.png)


---

## Key findings

- **Payment activity is growing fast.** About 2.81 billion transactions in the last 12 months, **+34.7%** on the previous 12. Amount grew +16.6% to about NPR 134.1 trillion, so growth in count is faster than growth in value.
- **Volume and value tell different stories.** Mobile Banking, QR-Based Payments and Wallet carry 75.6% of all transactions, yet RTGS alone carries 72.7% of the total amount with 0.03% of the count.
- **QR payments are the standout.** QR-Based Payments grew +82.6% in count and +66.6% in amount in the last 12 months. Its average value fell, so the growth comes from more, smaller payments.
- **Cash and card channels are shrinking.** ATM Cash Withdrawal, Debit Cards, Point of Sales and Branchless Banking all declined in transaction count over the last 12 months.
- **Kartik (roughly mid-October to mid-November) is the weakest month** for transaction count in every year, probably linked to the festival season. Amount shows no clear seasonal pattern.
- **Apparent growth can be a data artifact.** IPS looks like it grew +15.5%, but without its flagged spike months it fell -8.9%. Total monthly count also jumps when new instruments start reporting.

---

## Dataset

**File:** `Data/Cleaned/Nepal_Online_Payment_System.csv` (645 rows, 11 columns, one row per instrument per month)

**Source:** 
The dataset was compiled from the monthly Payment Systems Indicators published by the Payment Systems Department of Nepal Rastra Bank (NRB). It covers monthly payment transaction counts and amounts across different payment instruments from July 2023 to October 2026.

- **Publisher:** Nepal Rastra Bank
- **Source:** [NRB Payment Systems Indicators](https://www.nrb.org.np/category/indicators/)

| Column | Description |
|---|---|
| `period_end` | Reporting month (month start date, Jul 2023 to Oct 2026) |
| `bs_year`, `bs_month` | Nepali (Bikram Sambat) year and month |
| `fiscal_year_bs` | Nepali fiscal year (for example 2079/80) |
| `instrument` | Payment instrument (17 in total) |
| `category` | Instrument group (10 categories, for example Cards, Wallet & QR) |
| `txn_count` | Number of transactions in the month |
| `txn_amount_npr_million` | Transaction amount in NPR million |
| `avg_txn_value_npr` | Average value per transaction in NPR |
| `is_flagged` | True if the row has a data quality note |
| `flag_reason` | Reason for the flag (12 rows flagged) |

---

## Project structure

```
Nepal_Online_Payment_System/
├── Data/
│   ├── Cleaned/
│   │   └── Nepal_Online_Payment_System.csv
│   └── Raw source files/
├── Python/
│   ├── 01_file_inspection_and_eda.ipynb
│   ├── 02_transaction_trend_analysis.ipynb
│   ├── 03_Payment_Instrument_Performance_Analysis.ipynb
│   ├── requirements.txt
│   └── README.md
├── SQL/
│   ├── 01_data_overview.sql
│   ├── 02_totals_by_group.sql
│   ├── 03_filtering_and_top_n.sql
│   ├── 04_ctes_and_subqueries.sql
│   ├── 05_window_functions.sql
│   ├── 06_business_questions.sql
│   ├── 07_flagged_months_and_trends.sql
│   ├── 08_transaction_amount_analysis.sql
│   └── README.md
├── PowerBI/
│   ├── images/
│   ├── Nepal_Online_Payment_System_july_2023_to_oct_2026.pbix
│   └── README.md
├── .gitignore
└── README.md
```

---

## The three parts in short

### Python (3 notebooks)
1. **File inspection and EDA:** data types, missing values, flagged rows, the 40-month period, instrument coverage, summary statistics.
2. **Transaction trend analysis:** monthly totals, like-for-like growth, year-over-year growth by Nepali month and BS year, seasonality (seasonal index), instrument contribution.
3. **Payment instrument performance:** size, typical transaction value and its stability, growth, share changes, categories, the effect of flagged months, and a scorecard.

### SQL (8 files, PostgreSQL)
From basic (`COUNT`, `GROUP BY`) to advanced (CTEs, `LAG()`, `RANK()`, `FILTER`, running totals), using both transaction count and amount.

### Power BI (5 pages)
Overview, Growth, Seasonality, Data Quality, and Count vs Value, with measures for 12-month growth, share, trend labels, seasonal index, and growth with and without flagged months.

---

## Data quality and method notes

- **Uneven instrument coverage.** 14 instruments report in all 40 months. Faster Payment Systems (31 months), Other Retail Payments (29) and Cross Border QR Acquiring (25) have gaps, so totals jump when instruments start or stop reporting.
- **Partial BS years.** BS 2080 has 10 months and BS 2083 has 6, so monthly averages and 12-month windows are used instead of yearly totals.
- **Flagged months.** 12 rows are flagged: 10 IPS count spikes, one source revision and one possible preliminary figure.
- **Amount is dominated by RTGS** (about 73%), so amount totals and trends mostly reflect RTGS.
- **Mean vs median.** Averages of monthly percentage changes are distorted by spikes, so 12-month totals and medians are used.

---

## How to run

**Python**

```bash
python -m venv venv
venv\Scripts\activate          # Windows
# source venv/bin/activate     # macOS / Linux
pip install -r Python/requirements.txt
```

Open the notebooks in VS Code or Jupyter and run them from inside the `Python/` folder.

**SQL:** follow the setup in [SQL/README.md](SQL/README.md), then run the files in order.

**Power BI:** open the `.pbix` file in Power BI Desktop (details in [PowerBI/README.md](PowerBI/README.md)).

**Tools:** Python 3.12, pandas, NumPy, Matplotlib, Jupyter, PostgreSQL, Power BI Desktop, VS Code.

---

## Limitations

- The data is aggregated monthly, so there is no transaction-level detail.
- Only 40 months are available, so each Nepali month has 3 to 4 observations and seasonal patterns are indicative, not firm.
- Explanations such as the festival-season dip are hypotheses. The data does not prove the cause.
- The latest month (Oct 2026) may contain preliminary figures.

---

## Possible extensions

- A simple forecast of transaction count for the fastest-growing instruments.
- A like-for-like version of the dashboard that uses only fully reported instruments.

---

## Author

*Srijan Poudel*