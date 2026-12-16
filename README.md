# Banking-fraud-sql-analysis
End-to-end exploratory data analysis, 3NF relational normalisation, anf fraud risk analysis of 1,000,000 banking transactions in SQL Server (T-SQL).


# Banking & Transaction Fraud Risk Analysis (SQL Server)

## 📌 Project Overview
An end-to-end exploratory data analysis (EDA), relational database normalisation, and fraud risk investigation analysing **1,000,000 banking transactions** across **198,662 customers** using **Microsoft SQL Server (T-SQL)**.

The goal of this project is to uncover high-risk transaction channels, customer behavioural red flags, and spending anomalies to recommend practical fraud prevention controls for a UK retail banking environment.

---

## 🗄️ Database Architecture & Data Hygiene
Raw transaction logs were ingested into a staging table (`raw_transactions_import`), audited for completeness and consistency, and normalised into a 3NF relational schema:

* **`dbo.customers` (198,662 rows):** Deduplicated customer profiles (`customer_id` PK, `customer_age`, `credit_score`, `account_age_years`, `account_balance`) isolated using `ROW_NUMBER()` to retain each customer's latest profile snapshot.
* **`dbo.transactions` (1,000,000 rows):** Typed transaction events (`transaction_id` PK, `customer_id` FK, `transaction_date`, `transaction_time`, merchant details, security flags, and fraud labels).

### Key Data Audit Findings
* **Zero Duplicate Transactions:** Verified all `1,000,000` `transaction_id` records were unique.
* **100% Label Integrity:** All `944,745` legitimate rows mapped cleanly to `'None'`, and all `55,255` fraud rows mapped cleanly across 6 distinct fraud categories (**5.53% overall fraud rate**).
* **Unicode & Boundary Validation:** Confirmed international character encoding (e.g., `São Paulo`) and validated numeric bounds (`customer_age` 18–85, `credit_score` 300–850).

---

## 📂 Repository Structure
1. **`01_eda_and_data_cleaning.sql`** — Volume checks, duplicate detection, `NULL` audits, label consistency checks (`is_fraud` vs. `fraud_type`), and numeric range profiling.
2. **`02_schema_and_normalization.sql`** — Creation of `customers` and `transactions` tables, safe type casting (`TRY_CAST` / `TRY_CONVERT`), deduplication via `ROW_NUMBER()`, and Primary/Foreign Key constraints.
3. **`03_core_risk_analysis.sql`** — Financial loss breakdown by fraud type, channel/device risk rates, night-time merchant exposure, and credit score demographic profiling (`INNER JOIN`).
4. **`04_intermediate_fraud_checks.sql`** — Behavioural security signal analysis (failed PIN attempts & international spend) and spend-spike anomaly detection using a Common Table Expression (`CTE`).

---

## 📊 Key Analytical Findings

| Risk Area | Key Metric / Finding | Business Insight |
| :--- | :--- | :--- |
| **Overall Exposure** | **5.53%** fraud rate (**£12.60M** total loss) | 55,255 fraudulent transactions out of 1,000,000 total events. |
| **Top Loss Drivers** | **Friendly Fraud (£2.17M)** & **Card Cloning (£2.16M)** | Highest total financial losses, averaging **£236.52** per case. |
| **Night-Time Risk** | **Crypto (11.22%)**, **ATM (11.20%)**, **Jewelry (11.10%)** | Night-time transactions in high-risk categories suffer **2x** the bank's baseline fraud rate. |
| **Static Demographics** | Credit score bands stay flat (**5.52% – 5.60%**) | Credit score alone does not predict fraud; behavioural signals are essential. |
| **Failed PIN Attempts** | Jumps from **3.76%** (0 fails) to **19.99%** (3+ fails + international) | Failed login/PIN attempts combined with cross-border spend increase fraud likelihood by **>5x**. |
| **Spending Anomalies** | **3,936** fraud cases exceeded **3x** normal spend | Anomalous fraud averaged **~£1,350** vs. customers' normal **~£310** baseline. |

---

## 💡 Actionable Recommendations for Risk Teams
1. **Enforce Dynamic 2FA After 2 Failed Attempts:** Trigger mandatory Strong Customer Authentication (SCA) or temporary card freezes once a user hits **2 failed PIN/login attempts**, especially on international transactions where fraud reaches ~19–20%.
2. **Night-Time Step-Up Verification:** Apply extra friction (e.g., biometric/app approval) for high-risk merchant categories (**Crypto Exchanges, ATMs, Jewelry**) during night-time hours.
3. **Real-Time Spend Spike Alerts:** Flag transactions exceeding **3x a customer's rolling average spend** for automated SMS/app verification before settlement.

---

## 🛠️ Tools & SQL Techniques Used
* **Database:** Microsoft SQL Server (SSMS / T-SQL)
* **Techniques:** Relational Normalisation (3NF, PK/FK), Common Table Expressions (`CTE`), Window Functions (`ROW_NUMBER`), `INNER JOIN`, `CASE` Segmentation, Safe Type Casting (`TRY_CAST`, `TRY_CONVERT`).
