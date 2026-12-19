# Online Payment Fraud Analysis and Alert Prioritization

## Business question and decision

With 100 review slots per week, which rule finds more fraud-labeled payments? A simulated fraud operations lead will use the results to decide whether to keep reviewing the largest payments first or prioritize payments that are unusually large for their product group. The 100-slot capacity is a project assumption.

## Data and scope

Use Vesta’s anonymized IEEE-CIS training files, `train_transaction.csv` and `train_identity.csv`. One review represents one payment, identified by `TransactionID`. Use the identity file for descriptive analysis and keep all payments when joining it in PostgreSQL. The rule comparison uses transaction amounts, product codes, and elapsed transaction time. [IEEE-CIS Fraud Detection dataset](https://www.kaggle.com/competitions/ieee-fraud-detection/data)

## Review rules

1. **Baseline — Largest payments first.** Rank each week’s payments by `TransactionAmt`, highest first.
2. **Challenger — Unusually large payments within product group.** For each payment, calculate the percentage of earlier payments with the same `ProductCD` and an amount at or below its amount. Rank from highest to lowest percentage. For a missing product code or a group with no earlier history, use the overall earlier amount distribution.

## Historical evaluation

Use `TransactionDT` to form seven-day windows. Set the time cutoff after profiling and use the earlier windows to establish the reference distributions. Evaluate both rules on the same eligible transactions in the later windows. Select up to 100 payments per rule per week, breaking ties by ascending `TransactionID`. Use `isFraud` to measure outcomes after selecting the payments.

| Metric | Definition |
| --- | --- |
| **Primary · Fraud cases found per 100 reviews** | 100 × selected payments with `isFraud = 1` ÷ all selected payments. Pool counts across evaluation weeks for the overall rate. |
| **Secondary · Fraudulent payment value flagged** | Sum `TransactionAmt` for the selected payments with `isFraud = 1`. |

Recommend the challenger if it improves fraud cases found per 100 reviews and the improvement holds across weeks. Use flagged payment value to explain the tradeoff if the rules favor different outcomes. Keep the baseline if the comparison shows no clear gain in review yield.

## Deliverables

PostgreSQL validation and analysis queries, a Python notebook with the rule comparison, and a two-page Power BI report for fraud trends and review performance. The GitHub README will document the findings, limitations, and steps to reproduce the results.
