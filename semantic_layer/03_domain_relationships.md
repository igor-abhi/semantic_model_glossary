# Auto Finance Analytics — Domain Relationships & Join Paths

This file documents how all tables connect. Use it to determine the correct join path for any analytical question.

---

## Central Hub: FACT_LOAN_ACCOUNT

`FACT_LOAN_ACCOUNT` is the central fact table. Every other domain's fact tables link back to it via `LOAN_ACCOUNT_SK`. When joining across domains, always join through `FACT_LOAN_ACCOUNT`.

```
FACT_LOAN_APPLICATION  ──(LOAN_APPLICATION_SK)──►  FACT_LOAN_ACCOUNT
FACT_LOAN_BALANCE      ◄─(LOAN_ACCOUNT_SK)─────────────────────────
FACT_PAYMENT           ◄─(LOAN_ACCOUNT_SK)─────────────────────────
FACT_DELINQUENCY       ◄─(LOAN_ACCOUNT_SK)─────────────────────────
FACT_CHARGE_OFF        ◄─(LOAN_ACCOUNT_SK)─────────────────────────
FACT_REPOSSESSION      ◄─(LOAN_ACCOUNT_SK)─────────────────────────
FACT_BANKRUPTCY        ◄─(LOAN_ACCOUNT_SK)─────────────────────────
FACT_INSURANCE_POLICY  ◄─(LOAN_ACCOUNT_SK)─────────────────────────
FACT_CREDIT_BUREAU_RPT ◄─(LOAN_ACCOUNT_SK)─────────────────────────
```

---

## Complete Join Map

### Origination Domain

```sql
-- Application → Decision
FACT_LOAN_APPLICATION la
JOIN FACT_CREDIT_DECISION cd ON cd.LOAN_APPLICATION_SK = la.LOAN_APPLICATION_SK

-- Application → Bureau Inquiry
FACT_LOAN_APPLICATION la
JOIN FACT_CREDIT_BUREAU_INQUIRY bi ON bi.LOAN_APPLICATION_SK = la.LOAN_APPLICATION_SK

-- Application → Loan Account (funded loans only)
FACT_LOAN_APPLICATION la
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_APPLICATION_SK = la.LOAN_APPLICATION_SK
-- OR: acc.APPLICATION_ID = la.APPLICATION_ID

-- Funded Loan → Dealer Reserve
FACT_LOAN_ACCOUNT acc
JOIN FACT_DEALER_RESERVE dr ON dr.LOAN_APPLICATION_SK = acc.LOAN_APPLICATION_SK

-- Application → Dimensions
FACT_LOAN_APPLICATION la
JOIN DIM_DEALER    d  ON d.DEALER_SK    = la.DEALER_SK    AND d.CURR_IND = 'Y'
JOIN DIM_CUSTOMER  c  ON c.CUSTOMER_SK  = la.BORROWER_CUST_SK AND c.CURR_IND = 'Y'
JOIN DIM_VEHICLE   v  ON v.VEHICLE_SK   = la.VEHICLE_SK
JOIN DIM_PRODUCT   p  ON p.PRODUCT_SK   = la.PRODUCT_SK
JOIN DIM_DATE      dt ON dt.DATE_SK     = la.APPLICATION_DT_SK
JOIN DIM_CREDIT_TIER ct ON ct.CREDIT_TIER_SK = la.CREDIT_TIER_SK
```

### Servicing Domain

```sql
-- Loan Account → Monthly Balance History
FACT_LOAN_ACCOUNT acc
JOIN FACT_LOAN_BALANCE lb ON lb.LOAN_ACCOUNT_SK = acc.LOAN_ACCOUNT_SK

-- Loan Account → Status History
FACT_LOAN_ACCOUNT acc
JOIN FACT_ACCOUNT_STATUS_HISTORY ash ON ash.LOAN_ACCOUNT_SK = acc.LOAN_ACCOUNT_SK

-- Loan Account → Rate Change (logical relationship from DDL comments)
FACT_LOAN_ACCOUNT acc
JOIN FACT_RATE_CHANGE rc ON rc.LOAN_ACCOUNT_SK = acc.LOAN_ACCOUNT_SK

-- Loan Account → Title/Lien
FACT_LOAN_ACCOUNT acc
JOIN FACT_TITLE_LIEN tl ON tl.LOAN_ACCOUNT_SK = acc.LOAN_ACCOUNT_SK

-- Loan Account → Core Dimensions
FACT_LOAN_ACCOUNT acc
JOIN DIM_CUSTOMER    c   ON c.CUSTOMER_SK        = acc.BORROWER_CUST_SK AND c.CURR_IND = 'Y'
JOIN DIM_VEHICLE     v   ON v.VEHICLE_SK          = acc.VEHICLE_SK
JOIN DIM_DEALER      d   ON d.DEALER_SK           = acc.DEALER_SK       AND d.CURR_IND = 'Y'
JOIN DIM_PRODUCT     p   ON p.PRODUCT_SK          = acc.PRODUCT_SK
JOIN DIM_CREDIT_TIER ct  ON ct.CREDIT_TIER_SK     = acc.CREDIT_TIER_SK
JOIN DIM_LOAN_STATUS ls  ON ls.LOAN_STATUS_SK     = acc.CURRENT_LOAN_STATUS_SK
JOIN DIM_DATE        fdt ON fdt.DATE_SK           = acc.FUNDING_DT_SK
JOIN DIM_GEOGRAPHY   geo ON geo.STATE_CD          = acc.STATE_CD
```

### Payment Domain

```sql
-- Payment → Loan Account
FACT_PAYMENT pmt
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = pmt.LOAN_ACCOUNT_SK

-- Payment → Reversal (NSF)
FACT_PAYMENT pmt
LEFT JOIN FACT_PAYMENT_REVERSAL rev ON rev.PAYMENT_SK = pmt.PAYMENT_SK

-- Payment → Method Dimension
FACT_PAYMENT pmt
JOIN DIM_PAYMENT_METHOD pm ON pm.PAYMENT_METHOD_SK = pmt.PAYMENT_METHOD_SK

-- Payment → Date
FACT_PAYMENT pmt
JOIN DIM_DATE dt ON dt.DATE_SK = pmt.PAYMENT_DT_SK

-- Payment → PTP (if payment fulfilled a promise)
FACT_PAYMENT pmt
LEFT JOIN FACT_PROMISE_TO_PAY ptp ON ptp.PROMISE_TO_PAY_SK = pmt.PROMISE_TO_PAY_SK

-- Fee Assessment
FACT_FEE_ASSESSMENT fa
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = fa.LOAN_ACCOUNT_SK
JOIN DIM_DATE dt ON dt.DATE_SK = fa.ASSESSMENT_DT_SK

-- Autopay Enrollment (logical relationship from DDL comments)
FACT_AUTOPAY_ENROLLMENT ae
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = ae.LOAN_ACCOUNT_SK
JOIN DIM_PAYMENT_METHOD pm ON pm.PAYMENT_METHOD_SK = ae.PAYMENT_METHOD_SK

-- Payoff Quote (logical relationship from DDL comments)
FACT_PAYOFF_QUOTE pq
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = pq.LOAN_ACCOUNT_SK
```

### Delinquency & Collections Domain

```sql
-- Delinquency Snapshot → Loan Account
FACT_DELINQUENCY dq
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = dq.LOAN_ACCOUNT_SK
JOIN DIM_DATE dt ON dt.DATE_SK = dq.SNAPSHOT_DT_SK

-- Delinquency → Queue and Collector
FACT_DELINQUENCY dq
LEFT JOIN DIM_COLLECTION_QUEUE cq ON cq.COLLECTION_QUEUE_SK = dq.COLLECTION_QUEUE_SK
LEFT JOIN DIM_EMPLOYEE emp ON emp.EMPLOYEE_SK = dq.ASSIGNED_COLLECTOR_SK AND emp.CURR_IND = 'Y'

-- Collection Activity → Loan and Collector
FACT_COLLECTION_ACTIVITY ca
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = ca.LOAN_ACCOUNT_SK
LEFT JOIN DIM_EMPLOYEE emp ON emp.EMPLOYEE_SK = ca.COLLECTOR_EMPLOYEE_SK AND emp.CURR_IND = 'Y'
LEFT JOIN DIM_COLLECTION_QUEUE cq ON cq.COLLECTION_QUEUE_SK = ca.COLLECTION_QUEUE_SK
JOIN DIM_DATE dt ON dt.DATE_SK = ca.ACTIVITY_DT_SK

-- Collection Activity → PTP
FACT_COLLECTION_ACTIVITY ca
LEFT JOIN FACT_PROMISE_TO_PAY ptp ON ptp.COLLECTION_ACTIVITY_SK = ca.COLLECTION_ACTIVITY_SK

-- PTP → Payment (fulfillment)
FACT_PROMISE_TO_PAY ptp
LEFT JOIN FACT_PAYMENT pmt ON pmt.PAYMENT_SK = ptp.PAYMENT_SK

-- Loss Mitigation → Loan Account
FACT_LOSS_MITIGATION lm
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = lm.LOAN_ACCOUNT_SK

-- Skip Trace → Loan and Customer (logical relationship from DDL comments)
FACT_SKIP_TRACE st
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = st.LOAN_ACCOUNT_SK
JOIN DIM_CUSTOMER c ON c.CUSTOMER_SK = st.CUSTOMER_SK AND c.CURR_IND = 'Y'
```

### Charge-off & Recovery Domain

```sql
-- Charge-off → Loan Account
FACT_CHARGE_OFF co
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = co.LOAN_ACCOUNT_SK
JOIN DIM_DATE dt ON dt.DATE_SK = co.CHARGE_OFF_DT_SK
JOIN DIM_CREDIT_TIER ct ON ct.CREDIT_TIER_SK = co.CREDIT_TIER_SK

-- Recovery → Charge-off (parent)
FACT_RECOVERY r
JOIN FACT_CHARGE_OFF co ON co.CHARGE_OFF_SK = r.CHARGE_OFF_SK
JOIN DIM_DATE dt ON dt.DATE_SK = r.RECOVERY_DT_SK

-- Recovery Expense → Charge-off
FACT_RECOVERY_EXPENSE re
JOIN FACT_CHARGE_OFF co ON co.CHARGE_OFF_SK = re.CHARGE_OFF_SK
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = re.LOAN_ACCOUNT_SK

-- Portfolio Sale → Charge-off
FACT_PORTFOLIO_SALE ps
JOIN FACT_CHARGE_OFF co ON co.CHARGE_OFF_SK = ps.CHARGE_OFF_SK
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = ps.LOAN_ACCOUNT_SK

-- Net Loss (Gross Loss + Recovery + Portfolio Sale combined):
SELECT
    co.CHARGE_OFF_SK,
    co.TOTAL_CHARGED_OFF_AMT AS gross_loss,
    ISNULL(SUM(r.RECOVERY_AMOUNT_AMT), 0) AS total_recovery,
    co.TOTAL_CHARGED_OFF_AMT - ISNULL(SUM(r.RECOVERY_AMOUNT_AMT), 0) AS net_loss
FROM FACT_CHARGE_OFF co
LEFT JOIN FACT_RECOVERY r ON r.CHARGE_OFF_SK = co.CHARGE_OFF_SK
GROUP BY co.CHARGE_OFF_SK, co.TOTAL_CHARGED_OFF_AMT
```

### Repossession Domain

```sql
-- Repossession → Loan Account
FACT_REPOSSESSION rep
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = rep.LOAN_ACCOUNT_SK
JOIN DIM_VEHICLE v ON v.VEHICLE_SK = rep.VEHICLE_SK

-- Repo Expense → Repossession
FACT_REPO_EXPENSE rx
JOIN FACT_REPOSSESSION rep ON rep.REPOSSESSION_SK = rx.REPOSSESSION_SK
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = rx.LOAN_ACCOUNT_SK

-- Vehicle Auction → Repossession (one-to-one)
FACT_REPOSSESSION rep
LEFT JOIN FACT_VEHICLE_AUCTION va ON va.REPOSSESSION_SK = rep.REPOSSESSION_SK
LEFT JOIN DIM_AUCTION_COMPANY ac ON ac.AUCTION_COMPANY_SK = va.AUCTION_COMPANY_SK

-- Repossession → Charge-off (co is usually after repo)
FACT_REPOSSESSION rep
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = rep.LOAN_ACCOUNT_SK
LEFT JOIN FACT_CHARGE_OFF co ON co.LOAN_ACCOUNT_SK = rep.LOAN_ACCOUNT_SK
```

### Bankruptcy Domain

```sql
-- Bankruptcy → Loan Account + Customer
FACT_BANKRUPTCY bk
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = bk.LOAN_ACCOUNT_SK
JOIN DIM_CUSTOMER c ON c.CUSTOMER_SK = bk.CUSTOMER_SK AND c.CURR_IND = 'Y'
LEFT JOIN DIM_BANKRUPTCY_CHAPTER ch ON ch.CHAPTER_CD = bk.CHAPTER_CD
JOIN DIM_DATE filing_dt ON filing_dt.DATE_SK = bk.FILING_DT_SK

-- Proof of Claim → Bankruptcy
FACT_PROOF_OF_CLAIM poc
JOIN FACT_BANKRUPTCY bk ON bk.BANKRUPTCY_SK = poc.BANKRUPTCY_SK
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = poc.LOAN_ACCOUNT_SK

-- Reaffirmation → Bankruptcy
FACT_REAFFIRMATION ra
JOIN FACT_BANKRUPTCY bk ON bk.BANKRUPTCY_SK = ra.BANKRUPTCY_SK
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = ra.LOAN_ACCOUNT_SK

-- Trustee Payments → Bankruptcy
FACT_BK_TRUSTEE_PAYMENT tp
JOIN FACT_BANKRUPTCY bk ON bk.BANKRUPTCY_SK = tp.BANKRUPTCY_SK
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = tp.LOAN_ACCOUNT_SK
```

### Insurance Domain

```sql
-- Insurance Policy → Loan Account
FACT_INSURANCE_POLICY ip
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = ip.LOAN_ACCOUNT_SK
JOIN DIM_INSURANCE_TYPE it ON it.INSURANCE_TYPE_SK = ip.INSURANCE_TYPE_SK

-- Insurance Claim → Policy
FACT_INSURANCE_CLAIM ic
JOIN FACT_INSURANCE_POLICY ip ON ip.INSURANCE_POLICY_SK = ic.INSURANCE_POLICY_SK
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = ic.LOAN_ACCOUNT_SK

-- CPI Monitoring → Loan Account
FACT_CPI_MONITORING cpi
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = cpi.LOAN_ACCOUNT_SK
```

### Credit Bureau Domain

```sql
-- Bureau Report → Loan Account + Bureau
FACT_CREDIT_BUREAU_RPT cbr
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = cbr.LOAN_ACCOUNT_SK
JOIN DIM_CREDIT_BUREAU cb ON cb.CREDIT_BUREAU_SK = cbr.CREDIT_BUREAU_SK
JOIN DIM_CUSTOMER c ON c.CUSTOMER_SK = cbr.CUSTOMER_SK AND c.CURR_IND = 'Y'

-- Credit Score History → Customer
FACT_CREDIT_SCORE_HISTORY csh
JOIN DIM_CUSTOMER c ON c.CUSTOMER_SK = csh.CUSTOMER_SK AND c.CURR_IND = 'Y'
JOIN DIM_CREDIT_BUREAU cb ON cb.CREDIT_BUREAU_SK = csh.CREDIT_BUREAU_SK
LEFT JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = csh.LOAN_ACCOUNT_SK

-- Dispute → Loan, Customer, Bureau
FACT_DISPUTE_MANAGEMENT dm
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = dm.LOAN_ACCOUNT_SK
JOIN DIM_CUSTOMER c ON c.CUSTOMER_SK = dm.CUSTOMER_SK AND c.CURR_IND = 'Y'
JOIN DIM_CREDIT_BUREAU cb ON cb.CREDIT_BUREAU_SK = dm.CREDIT_BUREAU_SK
```

### Portfolio Performance Domain

```sql
-- Portfolio Snapshot (pre-aggregated — fastest for dashboards)
FACT_PORTFOLIO_SNAPSHOT ps
JOIN DIM_DATE dt ON dt.DATE_SK = ps.SNAPSHOT_DT_SK
LEFT JOIN DIM_CREDIT_TIER ct ON ct.CREDIT_TIER_SK = ps.CREDIT_TIER_SK
LEFT JOIN DIM_PRODUCT p ON p.PRODUCT_SK = ps.PRODUCT_SK

-- Vintage Performance → Dimensions
FACT_VINTAGE_PERFORMANCE vp
LEFT JOIN DIM_CREDIT_TIER ct ON ct.CREDIT_TIER_SK = vp.CREDIT_TIER_SK
LEFT JOIN DIM_PRODUCT p ON p.PRODUCT_SK = vp.PRODUCT_SK

-- Loss Forecast → Dimensions (CECL)
FACT_LOSS_FORECAST lf
JOIN DIM_DATE run_dt ON run_dt.DATE_SK = lf.FORECAST_RUN_DT_SK
LEFT JOIN DIM_CREDIT_TIER ct ON ct.CREDIT_TIER_SK = lf.CREDIT_TIER_SK
LEFT JOIN DIM_PRODUCT p ON p.PRODUCT_SK = lf.PRODUCT_SK

-- Account-Level Prepayment
FACT_PREPAYMENT pp
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = pp.LOAN_ACCOUNT_SK
JOIN DIM_DATE dt ON dt.DATE_SK = pp.PREPAYMENT_DT_SK
```

---

## Cross-Domain Joins (Complex Queries)

### Loss with Origination Characteristics
```sql
-- Answer: "What is the net loss rate by credit tier and vehicle condition?"
SELECT
    ct.CREDIT_TIER_CD,
    acc.VEHICLE_CONDITION_CD,
    COUNT(co.CHARGE_OFF_SK) AS charge_off_count,
    SUM(co.TOTAL_CHARGED_OFF_AMT) AS gross_loss,
    SUM(ISNULL(r_agg.total_recovery, 0)) AS total_recovery,
    SUM(co.TOTAL_CHARGED_OFF_AMT) - SUM(ISNULL(r_agg.total_recovery, 0)) AS net_loss,
    SUM(acc.ORIGINAL_LOAN_AMOUNT_AMT) AS original_balance
FROM FACT_CHARGE_OFF co
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = co.LOAN_ACCOUNT_SK
JOIN DIM_CREDIT_TIER ct ON ct.CREDIT_TIER_SK = co.CREDIT_TIER_SK
LEFT JOIN (
    SELECT CHARGE_OFF_SK, SUM(RECOVERY_AMOUNT_AMT) AS total_recovery
    FROM FACT_RECOVERY GROUP BY CHARGE_OFF_SK
) r_agg ON r_agg.CHARGE_OFF_SK = co.CHARGE_OFF_SK
GROUP BY ct.CREDIT_TIER_CD, acc.VEHICLE_CONDITION_CD;
```

### Delinquency with Origination Vintage
```sql
-- Answer: "What is the 90-day delinquency rate by vintage and MOB?"
SELECT
    acc.VINTAGE_MONTH_YYYYMM,
    lb.MONTHS_ON_BOOK_NBR,
    COUNT(*) AS active_accounts,
    SUM(CASE WHEN lb.DAYS_PAST_DUE_NBR >= 90 THEN 1 ELSE 0 END) AS dq90_count,
    CAST(SUM(CASE WHEN lb.DAYS_PAST_DUE_NBR >= 90 THEN 1 ELSE 0 END) AS DECIMAL(10,4))
        / NULLIF(COUNT(*), 0) * 100 AS dq90_rate_pct
FROM FACT_LOAN_BALANCE lb
JOIN FACT_LOAN_ACCOUNT acc ON acc.LOAN_ACCOUNT_SK = lb.LOAN_ACCOUNT_SK
GROUP BY acc.VINTAGE_MONTH_YYYYMM, lb.MONTHS_ON_BOOK_NBR
```

---

## Important Join Warnings

1. **SCD2 Dimensions** — Always add `AND d.CURR_IND = 'Y'` when joining DIM_CUSTOMER, DIM_DEALER, or DIM_EMPLOYEE to get the current record. For point-in-time joins, use `EFF_DT <= target_date AND (EXP_DT > target_date OR EXP_DT IS NULL)`.

2. **FACT_LOAN_BALANCE vs FACT_LOAN_ACCOUNT** — Use `FACT_LOAN_BALANCE` for historical month-end balance snapshots. Use `FACT_LOAN_ACCOUNT` for the current state of each loan.

3. **FACT_DELINQUENCY vs FACT_LOAN_BALANCE** — Both have `DAYS_PAST_DUE_NBR` at month-end. `FACT_DELINQUENCY` adds collections-specific fields (queue, PTP indicator). For simple DPD reporting, either works; for collections analysis, use `FACT_DELINQUENCY`.

4. **FACT_PORTFOLIO_SNAPSHOT** — Pre-aggregated for performance. Use this for dashboard queries across standard segments (tier, state, channel). For custom segmentations or account-level detail, go back to `FACT_LOAN_BALANCE`.

5. **Date SK format** — All `_DT_SK` values are YYYYMMDD integers. Do NOT filter as strings. Filter via DIM_DATE: `JOIN DIM_DATE d ON d.DATE_SK = x.SOME_DT_SK WHERE d.FULL_DATE BETWEEN '2024-01-01' AND '2024-12-31'`.

6. **NULL FKs** — Many `_SK` foreign keys are nullable (e.g., `COBORROWER_CUST_SK`, `LOAN_APPLICATION_SK` on funded loans acquired externally). Always use LEFT JOIN when the relationship is optional.

7. **One Charge-off per Loan** — `FACT_CHARGE_OFF` has a unique constraint on `LOAN_ACCOUNT_SK`. Do not worry about duplicates when joining charge-off to loan account.

8. **One Vehicle Auction per Repossession** — `FACT_VEHICLE_AUCTION` has a unique constraint on `REPOSSESSION_SK`. Safe for direct 1:1 join.

9. **Logical but Unenforced FKs** — Several tables have join columns documented in the DDL but not enforced in `12_foreign_keys.sql`, especially operational workflow tables. Use these logical joins carefully and validate row counts because orphaned records are possible in raw source loads.
