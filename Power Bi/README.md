# Power BI Dashboard: Nepal Online Payment System
 
An interactive dashboard on Nepal's monthly payment system statistics (July 2023 to October 2026). It covers both **transaction count** and **transaction amount** for 17 payment instruments, and uses the same definitions as the Python and SQL analysis: the **last 12 months (Nov 2025 to Oct 2026)** compared with the **previous 12 months (Nov 2024 to Oct 2025)**.
 
## Dashboard preview

### 1. Overview
![Overview](images/01_overview.png)

### 2. Growth
![Growth](images/02_growth.png)

### 3. Seasonality
![Seasonality](images/03_seasonality.png)

### 4. Data Quality
![Data Quality](images/04_data_quality.png)

### 5. Count vs Value
![Count vs Value](images/05_count_vs_value.png)
 
---
 
## Files
 
| File | Description |
|---|---|
| `Nepal_Online_Payment_System_july_2023_to_oct_2026.pbix` | The Power BI report |
| `images/` | Screenshots of each page |
| `Nepal_online_payment_dashboard.pdf` | PDF export of all 5 dashboard pages, to view without Power BI |

**View the dashboard:** [Open the PDF](Nepal_online_payment_dashboard.pdf)
 
**Data source:** `Data/Cleaned/Nepal_Online_Payment_System.csv` (645 rows, one row per instrument per month).
 
---
 
## Dashboard pages
 
| Page | What it shows |
|---|---|
| **1. Overview** | KPI cards for transactions and amount (last 12 months, growth), monthly trend of count and amount, transactions and amount by instrument, and a category slicer |
| **2. Growth** | Growth of count and amount by instrument (last 12 months vs previous 12), a detail table with share, trend label and a monthly sparkline |
| **3. Seasonality** | Seasonal index by Nepali month for count and amount, and month-by-year matrices |
| **4. Data Quality** | Instruments with missing months, the 12 flagged rows, and growth with and without flagged months |
| **5. Count vs Value** | Share of count vs share of amount, volume rank vs value rank, average value per transaction, and growth of count vs amount vs average value |
 
---
 
## Data model
 
- **`payments`**: the cleaned CSV (loaded in Power Query). `period_end` (text `YYYY-MM`) was converted to a date column `period_date`. A `BS Month No` column (Baisakh = 1 to Chaitra = 12) is used to sort Nepali months.
- **`Dim Date`**: a date table (Jul 2023 to Oct 2026), marked as the date table and related to `payments[period_date]` (one-to-many).
- **`_Measures`**: a table that holds only the measures.
 
---
 
## Main measures (DAX)
 
| Measure | Purpose |
|---|---|
| `Total Transactions`, `Total Amount (NPR M)` | Basic totals |
| `Transactions Last 12M`, `Transactions Previous 12M`, `Transaction Growth %` | The 12-month window comparison for count |
| `Amount Last 12M (NPR M)`, `Amount Previous 12M (NPR M)`, `Amount Growth %` | The same for amount |
| `Share Last 12M %`, `Amount Share Last 12M %` | Share of the total, last 12 months |
| `Trend Label` | Fast growing (25% or more), Growing (5% or more), Flat, Declining (below -5%), the same thresholds as the Python scorecard |
| `Seasonal Index`, `Amount Seasonal Index` | Each month compared with the average of its neighbouring months, averaged over the years |
| `Growth Excl Flagged %` | Growth using the average of non-flagged months in each window |
| `Rank by Count`, `Rank by Amount` | Rank of each instrument by volume and by value |
| `Avg Value Last 12M (NPR)`, `Avg Value Growth %` | Average value per transaction and its change |
 
The "last 12 months" window is calculated from the latest month in the data, so it moves forward when new months are added.
 
---
 
## Key findings
 
- **Transactions:** about 2.81 billion in the last 12 months, **+34.7%** vs the previous 12 months.
- **Amount:** about NPR 134.1 trillion in the last 12 months, **+16.6%**. Amount grows more slowly than count, so the average transaction is getting smaller overall.
- **Volume and value tell different stories.** Mobile Banking is first by count (30.5%) but third by amount (5.2%). RTGS is first by amount (72.7%) but 16th by count.
- **QR payments are the standout.** QR-Based Payments grew +82.6% in count and +66.6% in amount, but its average value fell -8.8%, so growth comes from more, smaller payments. RTGS grew mainly through larger transfers.
- **Cash and card channels are shrinking** in both count and amount (ATM Cash Withdrawal, Debit Cards, Point of Sales).
- **Kartik is the weakest month for count** (seasonal index about 0.91). The amount index is much noisier and shows no clear seasonal pattern.
- **Flagged months matter.** IPS growth is +15.45% with all months and **-8.94%** without the flagged spike months.
 
---
 
## Data quality notes
 
- 14 instruments report in all 40 months. Faster Payment Systems (31 months), Other Retail Payments (29) and Cross Border QR Acquiring (25) have gaps, so monthly totals jump when instruments start or stop reporting.
- BS 2080 has 10 months and BS 2083 has 6, so some cells in the month-by-year matrices are empty.
- 12 rows are flagged: 10 IPS count spikes, one Mobile Banking source revision (Nov 2023) and one Internet Banking amount drop (Oct 2026).
- RTGS holds about 73% of the amount, so amount totals, trends and the amount seasonal index mostly reflect RTGS.
- The seasonal index in Power BI is **approximate** (neighbouring-month method). The Python notebook removes a fitted growth trend, so the values differ, but Kartik is the weakest month in both.
- Each Nepali month has only 3 to 4 observations, so seasonality is indicative, not firm.
- The latest month (Oct 2026) may contain preliminary figures.
 
---
 
## How to open
 
1. Open the `.pbix` file in Power BI Desktop.
2. If asked, point the `payments` query to `Data/Cleaned/Nepal_Online_Payment_System.csv` (**Transform data → Data source settings**).
3. Click **Refresh**.
 
**Tools:** Power BI Desktop, Power Query, DAX.
 