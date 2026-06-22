# 🛡️ Insurance Claims Analysis — End-to-End Data Analytics Project

> Cleaning, modeling, and visualizing 10,000 insurance policy and claim records to uncover what's actually driving rejections, revenue, and risk — and what to do about it.

![Dashboard Preview](dashboard_preview.png)

---

## 📌 Why this project exists

Insurance companies sit on huge volumes of policy and claims data, but raw data rarely tells a clean story on its own. This project takes a 10,000-row insurance dataset through a **full analytics pipeline** — from messy raw CSV to a decision-ready Power BI dashboard — answering one core business question:

> **Where is this insurance portfolio losing efficiency, and which customer segments need attention?**

Rather than just reporting numbers, every step here is built to be *defensible* — each cleaning decision is backed by verification, not assumption.

---

## 🧱 Tech Stack

| Stage | Tool |
|---|---|
| Data Cleaning | Python (pandas) |
| Exploratory Analysis | Python (pandas, Jupyter) |
| Advanced Querying | SQL Server (T-SQL) |
| Visualization | Power BI |
| Documentation | Markdown / Word |

---

## 🗂️ Repository Structure

```
├── Insurance_original_dataset.csv      # Raw, unprocessed data (10,004 rows)
├── insurance_data_cleaning.ipynb       # Data cleaning & validation notebook
├── insurance_cleaned.csv               # Final cleaned dataset (10,000 rows)
├── Insurance_basic_eda.ipynb           # Exploratory Data Analysis notebook
├── Insurance_data_modeling.sql         # SQL queries (aggregations + window functions/CTEs)
├── Insurance_data_dashboard.pbix       # Power BI dashboard file
├── Insurance_Claim_insights.docx       # Business insights & recommendations
└── README.md
```

---

## 🔍 The Dataset

Each row represents one policy and its associated claim:

| Category | Fields |
|---|---|
| Policy Info | `PolicyNumber`, `CustomerID`, `Gender`, `Age`, `PolicyType`, `PolicyStartDate`, `PolicyEndDate` |
| Financials | `PremiumAmount`, `CoverageAmount` |
| Claim Info | `ClaimNumber`, `ClaimDate`, `ClaimAmount`, `ClaimStatus` |

**Policy Types covered:** Auto, Health, Home, Life, Travel
**Claim Statuses:** Settled, Rejected, Pending

---

## 🧹 Data Cleaning — Beyond the Obvious

Most cleaning checks (duplicates, negative values, out-of-range ages) came back clean. The one real issue was more interesting than a typical "fill the blanks" fix:

**The problem:** `ClaimDate` had 4,354 missing values.

**The investigation:** Instead of dropping or imputing them, I checked whether the nulls followed a pattern:

```python
df[df['ClaimDate'].isnull()]['ClaimStatus'].value_counts()
df[df['ClaimDate'].isnull()]['ClaimAmount'].describe()
```

**The finding:** Every single one of those 4,354 rows had `ClaimStatus == 'Rejected'` and `ClaimAmount == 0`. The data wasn't *missing* — it represented policies where **no claim was ever actually filed or processed**.

**The fix:** Rather than silently dropping rows or imputing fake dates, I added an explicit `ClaimFiled` (Yes/No) flag column — turning an ambiguous null into a meaningful, queryable signal.

Other cleaning steps:
- Standardized all date columns (`PolicyStartDate`, `PolicyEndDate`, `ClaimDate`) to a consistent format using `dayfirst=True`, since the source data was in `DD-MM-YYYY`
- Verified no duplicate records, no negative monetary values, and no out-of-range ages

---

## 📊 Exploratory Data Analysis

Key questions explored in `Insurance_basic_eda.ipynb`:
- Policy distribution across categories
- Premium and claim revenue by policy type
- Claim outcome breakdown by policy type (cross-tab)
- Claim amounts segmented by age group (`Young Adult`, `Adult`, `Middle Age`, `Senior`)
- Correlation between premium and coverage amount

---

## 🗃️ SQL Analysis — Beyond Basic Aggregation

`Insurance_data_modeling.sql` goes past simple `SUM`/`AVG`/`GROUP BY` to demonstrate row-level analytical thinking:

- **`RANK()` window function** — ranks individual claims within each policy type without collapsing the dataset
- **CTE-based settlement rate** — calculates claim settlement rate % per policy type using a `WITH` clause
- **Running total window function** — cumulative premium revenue by month
- **CTE + `ROW_NUMBER()`** — classic "top-N-per-group" pattern to find each customer's highest claim

---

## 📈 The Dashboard

Built in Power BI, the dashboard is structured around four questions:

1. **What's the portfolio's overall health?** → KPI cards (Total Policies, Premium, Claims, Settlement Rate %)
2. **Where is the money concentrated?** → Premium by Policy Type, Monthly Premium trend
3. **What's happening with claims?** → Claim Status distribution, Claim Filed vs Not Filed, PolicyType × ClaimStatus matrix
4. **Who's driving claim cost?** → Claim Amount by Age Group, Settlement Rate % by Policy Type

Interactive slicers (`Gender`, `AgeGroup`, `ClaimStatus`, `PolicyType`) let you filter the entire view by segment.

---

## 💡 Key Insights & Recommendations

| # | Insight | Recommendation |
|---|---|---|
| 1 | Travel Insurance drives 41.5% of policies and the highest premium revenue (₹24.76L) | Continue Travel marketing, but cross-sell Home/Life to reduce single-category dependency |
| 2 | Claim rejection rate (43.5%) exceeds settlement rate (33.9%) — all tied to claims that were never actually filed | Investigate documentation/eligibility friction; consider a pre-claim eligibility checker |
| 3 | Senior customers (60+) generate the highest claim amount (₹63.88L) of any age group | Explore risk-adjusted pricing and preventive care programs for seniors |
| 4 | Auto Insurance has the best settlement rate (35.4%); Life has the worst (30.9%) | Study Auto's claims workflow and apply learnings to Life insurance processing |
| 5 | Home Insurance is the smallest segment by both policy count and revenue | Run targeted awareness campaigns and cross-sell to existing Auto/Life customers |

Full write-up available in [`Insurance_Claim_insights.docx`](./Insurance_Claim_insights.docx).

---

## 🚀 How to Reproduce

1. Clone the repo
2. Run `insurance_data_cleaning.ipynb` on `Insurance_original_dataset.csv` to regenerate `insurance_cleaned.csv`
3. Run `Insurance_basic_eda.ipynb` for exploratory analysis
4. Load `insurance_cleaned.csv` into SQL Server and run `Insurance_data_modeling.sql`
5. Open `Insurance_data_dashboard.pbix` in Power BI Desktop and refresh the data source

---

## 🎯 What This Project Demonstrates

- Treating data cleaning as an investigative process, not a checklist
- Translating raw analysis into stakeholder-ready business recommendations
- Using SQL beyond basic aggregation (window functions, CTEs)
- Building a dashboard structured around business questions, not just available columns

---

## 📬 Connect

Feel free to reach out if you have questions about the methodology or want to discuss the analysis.

