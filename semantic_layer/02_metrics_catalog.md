# Auto Finance Analytics — Metrics Catalog

Authoritative KPI definitions with SQL calculation patterns. Use these formulas whenever a user asks for a metric by name or synonym.

---

## Origination Metrics

### Approval Rate
**Definition:** Percentage of applications that receive a credit approval (including countered).
```sql
-- Approval rate by month
SELECT
    d.CALENDAR_YEAR_NBR,
    d.CALENDAR_MONTH_NBR,
    COUNT(*) AS total_applications,
    SUM(CASE WHEN a.APPLICATION_STATUS_CD IN ('Approved','Countered','Funded') THEN 1 ELSE 0 END) AS approvals,
    CAST(SUM(CASE WHEN a.APPLICATION_STATUS_CD IN ('Approved','Countered','Funded') THEN 1 ELSE 0 END) AS DECIMAL(10,4))
        / NULLIF(COUNT(*), 0) * 100 AS approval_rate_pct
FROM FACT_LOAN_APPLICATION a
JOIN DIM_DATE d ON d.DATE_SK = a.APPLICATION_DT_SK
GROUP BY d.CALENDAR_YEAR_NBR, d.CALENDAR_MONTH_NBR;
```

### Funding Rate / Pull-Through Rate
**Definition:** Percentage of approved applications that actually fund.
```sql
SUM(CASE WHEN APPLICATION_STATUS_CD = 'Funded' THEN 1 ELSE 0 END)
/ NULLIF(SUM(CASE WHEN APPLICATION_STATUS_CD IN ('Approved','Funded') THEN 1 ELSE 0 END), 0) * 100
```

### Decline Rate
**Definition:** Percentage of applications declined.
```sql
SUM(CASE WHEN APPLICATION_STATUS_CD = 'Declined' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
```

### Average FICO at Origination
```sql
AVG(BORROWER_FICO_SCORE_NBR)  -- from FACT_LOAN_APPLICATION (funded apps only)
```

### Average LTV at Origination
```sql
AVG(LOAN_TO_VALUE_PCT)  -- from FACT_LOAN_APPLICATION (funded apps only)
```

### Average Loan Amount
```sql
AVG(ORIGINAL_LOAN_AMOUNT_AMT)  -- from FACT_LOAN_ACCOUNT
```

### Average APR
```sql
AVG(APR_PCT)  -- from FACT_LOAN_ACCOUNT; for WAC (weighted avg coupon) use weighted avg
-- WAC:
SUM(CURRENT_INTEREST_RATE_PCT * CURRENT_PRINCIPAL_BALANCE_AMT) / NULLIF(SUM(CURRENT_PRINCIPAL_BALANCE_AMT), 0)
```

### Auto-Decision Rate
```sql
SUM(CASE WHEN DECISION_METHOD_CD = 'Auto' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_CREDIT_DECISION
```

### Average Time to Decision (hours)
```sql
AVG(TIME_TO_DECISION_HOURS_NBR)  -- from FACT_LOAN_APPLICATION
```

### Average Time to Fund (hours)
```sql
AVG(TIME_TO_FUND_HOURS_NBR)  -- from FACT_LOAN_APPLICATION
```

### Dealer Reserve per Loan
```sql
AVG(DEALER_RESERVE_AMT)  -- from FACT_DEALER_RESERVE
```

---

## Portfolio / Balance Metrics

### AUM (Assets Under Management) / Total Portfolio Balance
```sql
-- Current portfolio balance
SELECT SUM(CURRENT_PRINCIPAL_BALANCE_AMT) AS aum
FROM FACT_LOAN_ACCOUNT
WHERE CURRENT_LOAN_STATUS_SK IN (
    SELECT LOAN_STATUS_SK FROM DIM_LOAN_STATUS WHERE PERFORMING_IND = 'Y' OR DELINQUENT_IND = 'Y'
);

-- Historical monthly AUM (use FACT_LOAN_BALANCE)
SELECT SNAPSHOT_MONTH_YYYYMM, SUM(PRINCIPAL_BALANCE_AMT) AS aum
FROM FACT_LOAN_BALANCE
GROUP BY SNAPSHOT_MONTH_YYYYMM;
```

### Active Account Count
```sql
SELECT COUNT(*) FROM FACT_LOAN_ACCOUNT
WHERE CURRENT_LOAN_STATUS_SK IN (SELECT LOAN_STATUS_SK FROM DIM_LOAN_STATUS WHERE CLOSED_IND = 'N');
```

### New Originations (monthly volume)
```sql
SELECT
    VINTAGE_MONTH_YYYYMM,
    COUNT(*) AS origination_count,
    SUM(ORIGINAL_LOAN_AMOUNT_AMT) AS origination_volume
FROM FACT_LOAN_ACCOUNT
GROUP BY VINTAGE_MONTH_YYYYMM;
```

### Weighted Average Coupon Rate (WAC)
```sql
SUM(CURRENT_INTEREST_RATE_PCT * CURRENT_PRINCIPAL_BALANCE_AMT) / NULLIF(SUM(CURRENT_PRINCIPAL_BALANCE_AMT), 0)
```

### Weighted Average FICO
```sql
-- Use FACT_PORTFOLIO_SNAPSHOT.WEIGHTED_AVG_FICO_NBR for segment-level
-- Or compute directly:
SELECT SUM(la.ORIGINAL_LOAN_AMOUNT_AMT * app.BORROWER_FICO_SCORE_NBR) / NULLIF(SUM(la.ORIGINAL_LOAN_AMOUNT_AMT), 0)
FROM FACT_LOAN_ACCOUNT la
JOIN FACT_LOAN_APPLICATION app ON app.LOAN_APPLICATION_SK = la.LOAN_APPLICATION_SK
```

---

## Delinquency Metrics

### Delinquency Rate (30+ DPD)
**Definition:** Percentage of active accounts/balances that are 30 or more days past due.
```sql
-- By count
SUM(CASE WHEN DAYS_PAST_DUE_NBR >= 30 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- From FACT_DELINQUENCY at month-end snapshot

-- By balance (preferred)
SUM(CASE WHEN DPD_BUCKET_CD NOT IN ('Current','1-29') THEN PRINCIPAL_BALANCE_AMT ELSE 0 END)
/ NULLIF(SUM(PRINCIPAL_BALANCE_AMT), 0) * 100
```

### 60+ DPD Rate
```sql
SUM(CASE WHEN DAYS_PAST_DUE_NBR >= 60 THEN PRINCIPAL_BALANCE_AMT ELSE 0 END)
/ NULLIF(SUM(PRINCIPAL_BALANCE_AMT), 0) * 100
```

### 90+ DPD Rate
```sql
SUM(CASE WHEN DAYS_PAST_DUE_NBR >= 90 THEN PRINCIPAL_BALANCE_AMT ELSE 0 END)
/ NULLIF(SUM(PRINCIPAL_BALANCE_AMT), 0) * 100
```

### Roll Rate (30 to 60)
**Definition:** Of accounts 30–59 DPD last month, what percentage moved to 60+ DPD this month.
```sql
-- Requires two consecutive monthly snapshots from FACT_DELINQUENCY
-- Join prior month 30-59 DPD loans to current month, check new DPD bucket
SUM(CASE WHEN curr.DPD_BUCKET_CD IN ('60-89','90-119','120+') THEN 1 ELSE 0 END)
/ NULLIF(COUNT(*), 0) * 100
-- WHERE prior.DPD_BUCKET_CD = '30-59'
```

### Past Due Amount
```sql
SUM(PAST_DUE_AMOUNT_AMT)  -- from FACT_DELINQUENCY where DAYS_PAST_DUE_NBR > 0
```

---

## Collections Metrics

### Contact Rate
**Definition:** Percentage of collection attempts that result in a Right Party Contact.
```sql
SUM(CASE WHEN CONTACT_RESULT_CD = 'Right Party Contact' THEN 1 ELSE 0 END)
/ NULLIF(COUNT(*), 0) * 100
-- from FACT_COLLECTION_ACTIVITY
```

### PTP Rate (Promise-to-Pay Rate)
**Definition:** Percentage of contacts that result in a promise to pay.
```sql
SUM(CASE WHEN DISPOSITION_CD = 'PTP' THEN 1 ELSE 0 END)
/ NULLIF(SUM(CASE WHEN CONTACT_RESULT_CD = 'Right Party Contact' THEN 1 ELSE 0 END), 0) * 100
```

### PTP Kept Rate
**Definition:** Percentage of PTPs that were honored by the borrower.
```sql
SUM(CASE WHEN PTP_STATUS_CD = 'Kept' THEN 1 ELSE 0 END)
/ NULLIF(SUM(CASE WHEN PTP_STATUS_CD IN ('Kept','Broken','Partial','Expired') THEN 1 ELSE 0 END), 0) * 100
-- from FACT_PROMISE_TO_PAY
```

### Collector Productivity (calls per agent per day)
```sql
COUNT(*) / COUNT(DISTINCT COLLECTOR_EMPLOYEE_SK) / COUNT(DISTINCT ACTIVITY_DT_SK)
-- from FACT_COLLECTION_ACTIVITY
```

### Deferral Rate
```sql
SUM(DEFERRALS_GRANTED_CNT) / NULLIF(COUNT(*), 0)
-- from FACT_LOAN_ACCOUNT; or
-- Count FACT_LOSS_MITIGATION WHERE ARRANGEMENT_TYPE_CD = 'Deferral' / active accounts
```

---

## Charge-off & Loss Metrics

### Gross Loss Rate (Annualized)
**Definition:** Annualized gross charge-offs as a percentage of average portfolio balance.
```sql
-- From FACT_PORTFOLIO_SNAPSHOT (pre-computed):
GROSS_LOSS_RATE_PCT

-- Manual calculation for a period:
SUM(GROSS_CHARGE_OFF_AMT) * 12 / NULLIF(AVG(TOTAL_PRINCIPAL_BALANCE_AMT), 0) * 100
-- Multiply by 12 to annualize a single month; use (12/n) for n months
```

### Net Loss Rate (NCO Rate, Annualized)
```sql
-- From FACT_PORTFOLIO_SNAPSHOT:
NET_LOSS_RATE_PCT

-- Manual:
(SUM(GROSS_CHARGE_OFF_AMT) - SUM(RECOVERY_AMT)) * 12 / NULLIF(AVG(TOTAL_PRINCIPAL_BALANCE_AMT), 0) * 100
```

### Loss Severity
**Definition:** Net loss as a percentage of the original loan amount for charged-off loans.
```sql
(SUM(co.TOTAL_CHARGED_OFF_AMT) - SUM(r.RECOVERY_AMOUNT_AMT))
/ NULLIF(SUM(co.ORIGINAL_LOAN_AMOUNT_AMT), 0) * 100
-- Join FACT_CHARGE_OFF co LEFT JOIN FACT_RECOVERY r ON r.CHARGE_OFF_SK = co.CHARGE_OFF_SK
```

### Cumulative Net Loss Rate (Vintage)
**Definition:** Lifetime net loss as a percentage of original vintage balance — the vintage curve metric.
```sql
CUMULATIVE_NET_LOSS_RATE_PCT  -- from FACT_VINTAGE_PERFORMANCE
-- At a given MOB:
(CUMULATIVE_GROSS_LOSS_AMT - CUMULATIVE_RECOVERY_AMT) / NULLIF(ORIGINAL_BALANCE_AMT, 0) * 100
```

### Recovery Rate
**Definition:** Cumulative recoveries as a percentage of the amount originally charged off.
```sql
SUM(RECOVERY_AMOUNT_AMT) / NULLIF(SUM(TOTAL_CHARGED_OFF_AMT), 0) * 100
-- Join FACT_RECOVERY to FACT_CHARGE_OFF
```

---

## Payment Metrics

### ACH Penetration Rate
**Definition:** Percentage of active accounts enrolled in autopay/ACH.
```sql
SUM(CASE WHEN AUTOPAY_IND = 'Y' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_LOAN_ACCOUNT
```

### NSF Rate
**Definition:** Percentage of payments returned for non-sufficient funds.
```sql
SUM(CASE WHEN r.REVERSAL_REASON_CD = 'NSF' THEN 1 ELSE 0 END)
/ NULLIF(COUNT(p.PAYMENT_SK), 0) * 100
-- FACT_PAYMENT p LEFT JOIN FACT_PAYMENT_REVERSAL r
```

### Payment Efficiency (% of scheduled payments received)
```sql
SUM(ACTUAL_PAYMENT_AMT) / NULLIF(SUM(SCHEDULED_PAYMENT_AMT), 0) * 100
-- from FACT_LOAN_BALANCE monthly snapshots
```

### Fee Waiver Rate
```sql
SUM(FEE_WAIVED_AMT) / NULLIF(SUM(FEE_AMOUNT_AMT), 0) * 100
-- from FACT_FEE_ASSESSMENT
```

### Fee Collection Rate
```sql
SUM(FEE_PAID_AMT) / NULLIF(SUM(FEE_AMOUNT_AMT) - SUM(FEE_WAIVED_AMT), 0) * 100
-- from FACT_FEE_ASSESSMENT
```

### Autopay Cancellation Rate
```sql
SUM(CASE WHEN STATUS_CD IN ('Cancelled','Suspended') THEN 1 ELSE 0 END)
/ NULLIF(COUNT(*), 0) * 100
-- from FACT_AUTOPAY_ENROLLMENT
```

### Payoff Quote Fulfillment Rate
```sql
SUM(CASE WHEN FULFILLED_IND = 'Y' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_PAYOFF_QUOTE
```

### Title/Lien Perfection Rate
```sql
SUM(CASE WHEN LIEN_PERFECTED_DT_SK IS NOT NULL THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_TITLE_LIEN
```

---

## Repossession Metrics

### Repossession Rate
```sql
COUNT(DISTINCT r.LOAN_ACCOUNT_SK) / NULLIF(COUNT(DISTINCT la.LOAN_ACCOUNT_SK), 0) * 100
-- FACT_REPOSSESSION r vs active FACT_LOAN_ACCOUNT la
```

### Average Repo Cycle Time (days)
```sql
AVG(TOTAL_REPO_CYCLE_DAYS_NBR)  -- from FACT_REPOSSESSION
```

### Redemption Rate
```sql
SUM(CASE WHEN REDEEMED_DT_SK IS NOT NULL THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_REPOSSESSION
```

### Sale to NADA Ratio
```sql
AVG(SALE_TO_NADA_PCT)  -- from FACT_VEHICLE_AUCTION
```

### Average Net Proceeds
```sql
AVG(NET_SALE_PROCEEDS_AMT)  -- from FACT_VEHICLE_AUCTION (computed column)
```

### Repo Expense per Unit
```sql
SUM(EXPENSE_AMOUNT_AMT) / NULLIF(COUNT(DISTINCT REPOSSESSION_SK), 0)
-- from FACT_REPO_EXPENSE
```

### Net Sale Proceeds
```sql
SUM(NET_SALE_PROCEEDS_AMT)
-- from FACT_VEHICLE_AUCTION
```

---

## Bankruptcy Metrics

### Bankruptcy Rate
```sql
COUNT(DISTINCT bk.LOAN_ACCOUNT_SK) / NULLIF(COUNT(DISTINCT la.LOAN_ACCOUNT_SK), 0) * 100
-- FACT_BANKRUPTCY bk vs FACT_LOAN_ACCOUNT la for the same period
```

### BK by Chapter Mix
```sql
COUNT(*) BY CHAPTER_CD  -- from FACT_BANKRUPTCY GROUP BY CHAPTER_CD
```

### Chapter 13 Cure Rate
**Definition:** Percentage of Ch. 13 cases that complete the plan (discharged) rather than convert or dismiss.
```sql
SUM(CASE WHEN OUTCOME_CD = 'Discharged' AND CHAPTER_CD = '13' THEN 1 ELSE 0 END)
/ NULLIF(SUM(CASE WHEN CHAPTER_CD = '13' AND OUTCOME_CD IN ('Discharged','Dismissed','Converted') THEN 1 ELSE 0 END), 0) * 100
```

### Proof of Claim Timeliness
```sql
SUM(CASE WHEN CLAIM_FILED_DT_SK <= CLAIMS_BAR_DT_SK THEN 1 ELSE 0 END)
/ NULLIF(SUM(CASE WHEN CLAIMS_BAR_DT_SK IS NOT NULL THEN 1 ELSE 0 END), 0) * 100
-- from FACT_PROOF_OF_CLAIM
```

### Reaffirmation Approval Rate
```sql
SUM(CASE WHEN STATUS_CD = 'Approved' THEN 1 ELSE 0 END)
/ NULLIF(SUM(CASE WHEN STATUS_CD IN ('Signed','Filed','Approved','Rejected','Rescinded') THEN 1 ELSE 0 END), 0) * 100
-- from FACT_REAFFIRMATION
```

---

## Insurance Metrics

### GAP Attachment Rate
**Definition:** Percentage of funded loans with GAP insurance.
```sql
COUNT(DISTINCT CASE WHEN it.INSURANCE_TYPE_CD = 'GAP' THEN ip.LOAN_ACCOUNT_SK END)
/ NULLIF(COUNT(DISTINCT la.LOAN_ACCOUNT_SK), 0) * 100
-- FACT_LOAN_ACCOUNT la LEFT JOIN FACT_INSURANCE_POLICY ip + DIM_INSURANCE_TYPE it
```

### GAP Claim Frequency
```sql
COUNT(DISTINCT CASE WHEN ic.CLAIM_TYPE_CD LIKE '%GAP%' THEN ic.LOAN_ACCOUNT_SK END)
/ NULLIF(COUNT(DISTINCT ip.LOAN_ACCOUNT_SK), 0) * 100
-- FACT_INSURANCE_CLAIM ic vs FACT_INSURANCE_POLICY ip where GAP
```

### CPI Force-Place Rate
```sql
SUM(CASE WHEN CPI_FORCED_IND = 'Y' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_INSURANCE_POLICY
```

### Claim Approval Rate
```sql
SUM(CASE WHEN CLAIM_STATUS_CD IN ('Approved','Paid') THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_INSURANCE_CLAIM
```

### Average Days Uninsured
```sql
AVG(DAYS_UNINSURED_NBR)
-- from FACT_CPI_MONITORING
```

---

## Credit Bureau Metrics

### FCRA Dispute Resolution Rate (within SLA)
```sql
SUM(CASE WHEN DAYS_TO_RESOLVE_NBR <= 30 THEN 1 ELSE 0 END)
/ NULLIF(COUNT(*), 0) * 100
-- from FACT_DISPUTE_MANAGEMENT
```

### Bureau Reporting Error Rate
```sql
SUM(CASE WHEN CORRECTION_MADE_IND = 'Y' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_DISPUTE_MANAGEMENT
```

### Bureau Reporting Rejection Rate
```sql
SUM(CASE WHEN REPORT_STATUS_CD = 'Rejected' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_CREDIT_BUREAU_RPT
```

### Dispute Escalation Rate
```sql
SUM(CASE WHEN ESCALATED_IND = 'Y' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0) * 100
-- from FACT_DISPUTE_MANAGEMENT
```

---

## Prepayment Metrics

### CPR (Conditional Prepayment Rate)
**Definition:** Annualized rate at which the pool prepays. Pre-calculated in `FACT_PORTFOLIO_SNAPSHOT.CPR_PCT`.
```
CPR = 1 - (1 - SMM)^12
SMM = Unscheduled Principal / Beginning Balance
```

### SMM (Single Monthly Mortality)
```sql
SMM_PCT  -- from FACT_PORTFOLIO_SNAPSHOT or FACT_PREPAYMENT
```

---

## CECL / Loss Reserve Metrics

### Expected Credit Loss (ECL)
```
ECL = PD_ESTIMATE_PCT / 100 × LGD_ESTIMATE_PCT / 100 × EAD_AMT
```
**Pre-computed** in `FACT_LOSS_FORECAST.EXPECTED_CREDIT_LOSS_AMT`.

### CECL Reserve Coverage Ratio
```sql
SUM(EXPECTED_CREDIT_LOSS_AMT) / NULLIF(SUM(FORECAST_BALANCE_AMT), 0) * 100
-- from FACT_LOSS_FORECAST WHERE SCENARIO_CD = 'Base'
```

### CECL Scenario Lift
**Definition:** Stress scenario expected loss relative to base expected loss for the same forecast run, period, and segment.
```sql
SUM(CASE WHEN SCENARIO_CD IN ('Adverse','Severely Adverse') THEN EXPECTED_CREDIT_LOSS_AMT ELSE 0 END)
/ NULLIF(SUM(CASE WHEN SCENARIO_CD = 'Base' THEN EXPECTED_CREDIT_LOSS_AMT ELSE 0 END), 0)
```

### Concentration Share
```sql
SUM(segment_balance_amt) / NULLIF(SUM(total_balance_amt), 0) * 100
-- Use FACT_PORTFOLIO_SNAPSHOT.TOTAL_PRINCIPAL_BALANCE_AMT by segment vs total.
```

---

## Standard Segmentation Dimensions

For any metric above, standard segmentation breakdowns are:
- **By Credit Tier**: `JOIN DIM_CREDIT_TIER ON CREDIT_TIER_SK` → group by `CREDIT_TIER_CD`
- **By Vintage**: group by `VINTAGE_MONTH_YYYYMM`
- **By State/Geography**: `JOIN DIM_GEOGRAPHY ON STATE_CD` → group by `STATE_NM`, `REGION_NM`
- **By Product**: `JOIN DIM_PRODUCT ON PRODUCT_SK` → group by `PRODUCT_NM`, `VEHICLE_CONDITION_CD`
- **By Channel**: group by `CHANNEL_CD`
- **By Dealer**: `JOIN DIM_DEALER ON DEALER_SK` → group by `DEALER_NM`, `DEALER_GROUP_NM`
- **By Month/Quarter/Year**: `JOIN DIM_DATE` → group by `CALENDAR_YEAR_NBR`, `CALENDAR_QTR_NBR`, `CALENDAR_MONTH_NBR`
- **By MOB**: group by `MONTHS_ON_BOOK_NBR` (from FACT_LOAN_BALANCE)

---

## Metric Selection Rules

- Use balance-weighted rates when the user asks about portfolio risk, investor reporting, loss exposure, or balance impact.
- Use count-weighted rates when the user asks about account incidence, operational workload, contact effectiveness, or borrower/customer frequency.
- For current portfolio KPIs, use `FACT_LOAN_ACCOUNT`; for historical month-end KPIs, use `FACT_LOAN_BALANCE` or `FACT_PORTFOLIO_SNAPSHOT`.
- For standard portfolio KPIs already stored in `FACT_PORTFOLIO_SNAPSHOT`, prefer the pre-computed fields unless the user requests a custom denominator or a loan-level filter not present in that table.
- For recoveries, use `NET_RECOVERY_AMT` when collection expenses must be netted; use `RECOVERY_AMOUNT_AMT` when calculating gross recovery rate.
- For prepayment, full payoff and curtailment both matter, but CPR/SMM should be based on unscheduled principal, not total payment amount.
