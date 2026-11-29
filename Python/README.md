# Nepal Online Payment System Analysis
 
An exploratory analysis of Nepal's monthly payment system statistics (July 2023 to October 2026), covering 17 payment instruments across 10 categories. The project looks at how payment activity is growing, which instruments matter most by volume and by value, which ones are growing or declining, and how reliable the underlying data is.
 
This repository currently contains the **Python analysis** (three notebooks). A SQL analysis notebook is planned next.
 
---
 
## Key findings
 
- **Payment activity is growing fast.** Total monthly transaction count rose from about 100M (Jul 2023) to about 267M (Oct 2026), roughly 2.6x. Average monthly count grew +57.1%, +34.3% and +30.5% in BS 2081, 2082 and 2083, so growth continues but is slowing.
- **Volume and value tell different stories.** In the last 12 months, Mobile Banking (30.5%), QR-Based Payments (24.7%) and Wallet (20.4%) carry 75.6% of all transactions, yet RTGS alone carries 72.7% of the total amount with only 0.03% of the count.
- **QR payments are the standout.** QR-Based Payments grew +82.6% in the last year (+338.8% since the first year), and its share of transactions among fully reported instruments more than doubled (13.3% to 28.1%).
- **Cash and card channels are shrinking.** ATM Cash Withdrawal (-9.1%), Debit Cards (-10.4%), Point of Sales (-24.7%) and Branchless Banking (-12.0%) all declined in the last 12 months.
- **Transaction sizes span almost five orders of magnitude**, from about NPR 1,100 (Wallet) to about NPR 80 million (RTGS). ECC has the most stable transaction value, while RTGS and IPS swing the most.
- **Kartik (roughly mid-October to mid-November) is the weakest month** for transaction count in every year, probably linked to the festival season.
- **Apparent growth can be a data artifact.** IPS looks like it grew +15.5%, but without its flagged spike months it fell -8.9%. Similarly, the largest monthly jump in the total count (+25.6%, May 2024) falls to +13.9% when only instruments reported in every month are compared.
---
 
## Dataset
 
**File:** `Data/Cleaned/Nepal_Online_Payment_System.csv` (645 rows, 11 columns, one row per instrument per month)
 
**Source:** monthly payment system reports (PDF), compiled into one cleaned file. *(Add the publisher name and link here.)*
 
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
│   └── requirements.txt
├── .gitignore
└── README.md
```
 
---
 
## Notebooks
 
### 01. File inspection and EDA
Checks the cleaned file before any analysis: shape and data types, missing values, flagged rows, the reporting period (40 continuous months), how many instruments report in each month, an availability matrix (instrument by month), summary statistics, and the distribution of average transaction value by instrument.
 
### 02. Transaction trend analysis
How activity changes over time.
- Monthly totals for count and amount, and month-on-month growth
- Like-for-like growth using only instruments reported in all 40 months
- Year-over-year growth by Nepali month and by BS year (using monthly averages, because some years are partial)
- Seasonality using a seasonal index (trend removed)
- Instrument contribution, top 5 instruments per year, and average transaction value per instrument
### 03. Payment instrument performance analysis
How each instrument performs, in 10 steps: data coverage, size (last 12 months), typical transaction value and its stability, growth (last 12 months vs previous 12 months and vs the first 12 months), month-to-month stability, share changes over time, category comparison, the effect of flagged months, a scorecard combining all measures, and key findings.
 
---
 
## Data quality and method notes
 
These issues affected the results, and the notebooks handle them explicitly.
 
- **Uneven instrument coverage.** 14 instruments report in all 40 months. Faster Payment Systems (31 months), Other Retail Payments (29) and Cross Border QR Acquiring (25) have gaps, so totals jump when instruments start or stop reporting. Comparisons use like-for-like sets or windows where all instruments report.
- **Partial BS years.** BS 2080 has 10 months and BS 2083 has 6, so yearly totals are not comparable. Monthly averages and 12-month windows are used instead.
- **Flagged months.** 12 rows are flagged: IPS count spikes (10), source revisions and a possible preliminary figure. IPS growth is reported both with and without flagged months.
- **Mean vs median.** Averaging monthly percentage changes is distorted by spikes and zig-zag series, so 12-month totals, medians and a trend-adjusted deviation measure are used.
- **Units.** Transaction amount is in NPR million, and values in tables are converted to millions or trillions for readability.
---
 
## How to run
 
```bash
# 1. Create and activate a virtual environment
python -m venv venv
venv\Scripts\activate          # Windows
# source venv/bin/activate     # macOS / Linux
 
# 2. Install the requirements
pip install -r Python/requirements.txt
 
# 3. Open the notebooks in VS Code or Jupyter and run them from top to bottom
```
 
The notebooks read the data with the relative path `../Data/Cleaned/Nepal_Online_Payment_System.csv`, so run them from inside the `Python/` folder.
 
**Tools:** Python 3.12, pandas, NumPy, Matplotlib, Jupyter, VS Code.
 
---
 
## Limitations
 
- The data is aggregated monthly, so there is no transaction-level detail.
- Only 40 months are available, so seasonal patterns rest on 3 to 4 observations per month and are indicative, not firm.
- Explanations such as the festival-season dip are hypotheses. The data does not prove the cause.
- The latest month (Oct 2026) may contain preliminary figures.
---
 
## Next steps
 
- **SQL analysis (planned).** Business questions answered with SQL: top instruments by volume and value, month-on-month growth with window functions (`LAG()`), market-share changes, year-over-year growth, ranking with `RANK()`, category performance, and fastest-growing and declining instruments.
---
 
## Author
 
*Srijan Poudel*
 