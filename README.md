# Enterprise HR Workforce & Talent Analytics Platform (DEPI 2026)

**Initiative:** Digital Egypt Pioneers Initiative (DEPI)  
**Track:** Professional Data Analysis  
**Cohort Group:** `ONL5_DAT3_G4`  
**Tech Stack:** Microsoft Excel · Python (Pandas, NumPy, Matplotlib, Seaborn) · SQL · Power BI (Power Query & DAX) · Tableau

---

## Project Overview
An end-to-end HR workforce intelligence and talent analytics platform integrating **9 operational HR tables (6,267 records, 72 raw columns, 2018–2026)** into a validated relational Star/Snowflake schema and dual interactive dashboards (**Power BI & Tableau**) to diagnose attrition hotspots, optimize hiring conversion, benchmark compensation equity, and evaluate succession readiness.

## Key Verified Insights
- **Workforce & Attrition:** 200 total employees (165 Active / 35 Terminated = **17.5% roster attrition**), peaking in **Production (33.3%)**, **IT Support (28.6%)**, and **Logistics (28.0%)** vs. **0.0% in R&D**.
- **Data Quality Reconciliation:** 100% referential integrity (**0 orphan keys, 0 duplicates**). Reconciled the 165 vs. 177 Dec 2026 headcount gap to **12 future-dated terminations (2027–2032)** and flagged 31 future-dated performance reviews.
- **Recruitment Funnel:** **1,986 applications → 110 hires (5.54% conversion)** across 47 open roles; average Time-to-Hire is **22.2 days**, led in volume by Employee Referrals (424) and Job Fairs (411).
- **Compensation & Engagement:** Mean salary **$87,694** (median **$75,953**); uniform **+9.99%** raise rate across Merit (242) and Promotion (205); **Work-Life Balance (3.02/5)** is the lowest employee survey score.
- **Skills & Succession:** **491 completed courses** (avg score **87.26**), **633 mapped skills**, and only **36.2% (17/47)** of open positions have a *Ready Now* internal successor.

## Repository Structure
```text
├── 01_Data/
│   ├── Raw/HR_Analytics project depi 2026.xlsx
│   └── Cleaned/
├── 02_Code/
│   ├── Python/          # EDA, Cleaning & Data Quality Audit Notebooks/Scripts
│   └── SQL/             # Schema, Joins & KPI Benchmark Queries
├── 03_Dashboards/
│   ├── PowerBI/         # .pbix file + dashboard screenshots
│   └── Tableau/         # .twbx file + storyboard screenshots
├── 04_Documentation/
│   ├── HR_Analytics_Project_Proposal_Final.docx
│   ├── HR_Analytics_Project_Overview_Final.docx
│   └── HR_Analytics_Technical_Documentation_Final.docx
├── 05_Presentation_and_Infographic/
│   ├── HR_Analytics_Presentation_Final.pptx
│   ├── DEPI_HR_Analytics_Infographic_Final.pptx
│   └── DEPI_HR_Analytics_Infographic_Final.png
└── README.md
```

## Team Members (`ONL5_DAT3_G4`)
1. **Nahla Tareq Said Said** (نهله طارق سيد سيد)
2. **Eman Reda Mohamed Ali** (إيمان رضا محمد علي)
3. **Roqaya Ahmed El-Sayed** (رقية أحمد السيد)
4. **Ahmed Qarny Rabie** (أحمد قرني ربيع)
