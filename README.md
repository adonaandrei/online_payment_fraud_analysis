# Online Payment Fraud Analysis and Alert Prioritization

## Business question

With 100 payment reviews available per week, which rule would help a
simulated fraud operations team find more fraud-labeled payments:
reviewing the largest payments first or prioritizing payments that
are unusually large for their product group?

## Key result

Product-relative ranking found **6.88 fraud cases per 100 reviews**,
compared with **1.88** for largest-payment-first. Each rule used
800 review slots across eight evaluation weeks.

| Review rule | Reviews | Fraud cases found | Cases per 100 reviews | Fraud value flagged |
| --- | ---: | ---: | ---: | ---: |
| Largest payment first | 800 | 15 | 1.88 | 39,110.07 |
| Product-relative amount | 800 | 55 | 6.88 | 50,207.49 |

**Recommendation.** Pilot product-relative ranking. In the historical
backtest, it surfaced five more fraud cases per 100 reviews at the
same review capacity. Flagged value measures the value of fraud-labeled
payments selected for review. Estimating losses prevented would require
intervention and recovery data.

## How I built it

1. **Python and pandas.** Profiled the source files and checked transaction
   IDs, missing values, fraud labels, amounts, and time coverage.
2. **PostgreSQL.** Joined identity records onto transactions and validated
   that the join preserved one row per payment, the transaction count,
   and the payment total. Summarized fraud by week and product group.

   **PostgreSQL validation:** The `LEFT JOIN` preserved all **590,540 payments**, with one row per `TransactionID` and the same total payment amount as the source. **144,233 payments (24.42%)** had a matching identity record.

3. **Python.** Used weeks 1–18 to establish reference payment amounts and
   backtested both rules on the same payments in weeks 19–26.
4. **Power BI.** Built two report pages covering fraud patterns and
   the rule comparison.

[IEEE-CIS Fraud Detection dataset](https://www.kaggle.com/competitions/ieee-fraud-detection/data)

## Power BI report

### Fraud Overview

![Fraud Overview showing reference-period KPIs, weekly fraud rate, and product breakdowns](dashboards/screenshots/fraud-overview.png)

### Fraud Review Rule Backtest

![Backtest comparing both rules at 100 reviews per week](dashboards/screenshots/fraud-rule-backtest.png)

## How to reproduce

1. Download `train_transaction.csv` and `train_identity.csv` and place them
   in `data/raw/`. [IEEE-CIS Fraud Detection dataset](https://www.kaggle.com/competitions/ieee-fraud-detection/data)
2. In VS Code, select a Jupyter kernel with `pandas` and `numpy` and run the
   profiling cells through the SQL-ready CSV export. This creates
   `data/clean/sql_transactions.csv` and `data/clean/sql_identity.csv`.
   [Analysis notebook](notebooks/fraud_eda.ipynb)
3. In PostgreSQL, create the tables and import the two clean CSVs into
   `public.fraud_transactions` and `public.fraud_identity`, respectively.
   Enable CSV headers when importing so PostgreSQL skips the first row.
   Create the transaction view and run the validation queries.
   [Create tables](sql/01_create_tables.sql) · [Create view](sql/02_create_transaction_view.sql) · [Validate view](sql/03_validate_transaction_view.sql)
4. **Phase 4 export.** Run the reference-period summary query and export its
   full result set as a comma-delimited CSV with column headers. Save it
   locally as `fraud_reference_summary.csv`. This is the **Reference Summary**
   source used by **Fraud by Product** and **Fraud by Week**.
   [Phase 4 SQL query](sql/05_explore_fraud_patterns.sql)
5. **Phase 5 export.** Run the remaining notebook cells in order, including
   the final export cell. Use the printed path to locate
   `fraud_rule_backtest_weekly.csv`. The **Rule Backtest** source should have
   16 data rows, one for each rule in each of the eight evaluation weeks.
   [Analysis notebook](notebooks/fraud_eda.ipynb)
6. Open the project in Power BI Desktop. In **Home > Transform data**, select
   **Reference Summary** and open **Advanced Editor**. Replace the path in
   `File.Contents` with the absolute path to your Phase 4 CSV. Repeat for
   **Rule Backtest** using your Phase 5 CSV. Select **Close & Apply**, then
   **Home > Refresh**. [Power BI project](dashboards/Fraud%20Overview.pbip) ·
   [Power BI Desktop refresh](https://learn.microsoft.com/en-us/power-bi/connect-data/refresh-data)
