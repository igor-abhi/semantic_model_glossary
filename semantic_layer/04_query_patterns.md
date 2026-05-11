# Auto Finance Analytics - Query Patterns

Use these patterns to translate user questions into reliable SQL. The warehouse uses SQL Server syntax, `DIM_DATE.DATE_SK` integer date keys, and `FACT_LOAN_ACCOUNT` as the account hub.

---

## Universal Query Contract

Before writing SQL, resolve:
- Metric: the KPI or measure requested.
- Population: applications, funded loans, active accounts, charged-off accounts, repossessions, bankruptcies, policies, disputes, or portfolio aggregate rows.
- Grain: event, account, month-end loan snapshot, portfolio segment, vintage-MOB, or forecast period.
- Time basis: application date, funding date, payment date, snapshot date, charge-off date, sale date, filing date, report cycle, or forecast run date.
- Segmentation: tier, vintage, dealer, state, product, channel, vehicle condition, MOB, collector, bureau, bankruptcy chapter, insurance type, or scenario.

If the user asks for "by month", group on `DIM_DATE.CALENDAR_YEAR_NBR` and `DIM_DATE.CALENDAR_MONTH_NBR` or the table's `*_YYYYMM` column. If a period is relative, join to `DIM_DATE` and filter on `FULL_DATE`.

---

## Active Account Population

Use this denominator for most current portfolio questions:

```sql
FROM FACT_LOAN_ACCOUNT acc
JOIN DIM_LOAN_STATUS ls
  ON ls.LOAN_STATUS_SK = acc.CURRENT_LOAN_STATUS_SK
WHERE ls.CLOSED_IND = 'N'
```

For performance-risk views, include performing and delinquent statuses and exclude charged-off/closed statuses unless the user explicitly asks for closed, paid-off, or charged-off loans.

---

## Historical Portfolio Balance

Use `FACT_LOAN_BALANCE` for loan-level month-end history:

```sql
SELECT
    lb.SNAPSHOT_MONTH_YYYYMM,
    SUM(lb.PRINCIPAL_BALANCE_AMT) AS principal_balance_amt,
    COUNT(DISTINCT lb.LOAN_ACCOUNT_SK) AS account_cnt
FROM FACT_LOAN_BALANCE lb
JOIN DIM_LOAN_STATUS ls
  ON ls.LOAN_STATUS_SK = lb.LOAN_STATUS_SK
WHERE ls.CLOSED_IND = 'N'
GROUP BY lb.SNAPSHOT_MONTH_YYYYMM;
```

Use `FACT_PORTFOLIO_SNAPSHOT` for faster dashboard-style totals where requested filters exist as aggregate dimensions.

---

## Origination Funnel

Use `FACT_LOAN_APPLICATION` for application and approval questions. Use `FACT_LOAN_ACCOUNT` for funded-book characteristics.

```sql
SELECT
    d.CALENDAR_YEAR_NBR,
    d.CALENDAR_MONTH_NBR,
    COUNT(*) AS applications_cnt,
    SUM(CASE WHEN a.APPLICATION_STATUS_CD IN ('Approved','Countered','Funded') THEN 1 ELSE 0 END) AS approved_cnt,
    SUM(CASE WHEN a.APPLICATION_STATUS_CD = 'Funded' THEN 1 ELSE 0 END) AS funded_cnt
FROM FACT_LOAN_APPLICATION a
JOIN DIM_DATE d
  ON d.DATE_SK = a.APPLICATION_DT_SK
GROUP BY d.CALENDAR_YEAR_NBR, d.CALENDAR_MONTH_NBR;
```

Approval rate denominator is submitted applications. Pull-through denominator is approved/countered applications unless the user defines a different base.

---

## Delinquency Snapshot

Use `FACT_DELINQUENCY` when the question involves queues, collectors, PTP, bankruptcy/repo flags, SCRA, or skip. Use `FACT_LOAN_BALANCE` for simple historical DPD and balance trends.

```sql
SELECT
    dq.SNAPSHOT_DT_SK,
    SUM(CASE WHEN dq.DAYS_PAST_DUE_NBR >= 30 THEN dq.PRINCIPAL_BALANCE_AMT ELSE 0 END)
      / NULLIF(SUM(dq.PRINCIPAL_BALANCE_AMT), 0) * 100 AS dq30_bal_rate_pct
FROM FACT_DELINQUENCY dq
GROUP BY dq.SNAPSHOT_DT_SK;
```

Roll-rate queries require self-joining consecutive snapshots at the same loan grain. Do not compute roll rates from aggregated portfolio snapshots.

---

## Cross-Domain One-To-Many Guard

When joining accounts to event facts, aggregate child rows first:

```sql
WITH pmt AS (
    SELECT LOAN_ACCOUNT_SK, SUM(TOTAL_PAYMENT_AMT) AS total_payment_amt
    FROM FACT_PAYMENT
    WHERE PAYMENT_STATUS_CD = 'Cleared'
    GROUP BY LOAN_ACCOUNT_SK
)
SELECT
    ct.CREDIT_TIER_CD,
    SUM(acc.ORIGINAL_LOAN_AMOUNT_AMT) AS original_balance_amt,
    SUM(pmt.total_payment_amt) AS payment_amt
FROM FACT_LOAN_ACCOUNT acc
LEFT JOIN pmt
  ON pmt.LOAN_ACCOUNT_SK = acc.LOAN_ACCOUNT_SK
JOIN DIM_CREDIT_TIER ct
  ON ct.CREDIT_TIER_SK = acc.CREDIT_TIER_SK
GROUP BY ct.CREDIT_TIER_CD;
```

This pattern applies to payments, recoveries, collection activities, PTPs, repo expenses, trustee payments, claims, score history, and disputes.

---

## SQL Server Conventions

- Use `CAST(... AS DECIMAL(18,4)) / NULLIF(..., 0)` for ratios.
- Use `ISNULL(x, 0)` for nullable measures in arithmetic.
- Use `LEFT JOIN` for optional relationships such as co-borrower, bankruptcy, auction, insurance claim, reaffirmation, and dispute.
- Use `CURR_IND = 'Y'` for current SCD2 joins to `DIM_CUSTOMER`, `DIM_DEALER`, and `DIM_EMPLOYEE`.
- Prefer table aliases that reveal the domain: `acc`, `app`, `lb`, `dq`, `pmt`, `co`, `rec`, `repo`, `bk`, `ps`, `vp`.

---

## Current vs Historical vs Workflow

Many operational tables represent workflows rather than final business outcomes:
- Payoff quote is a request/quote; fulfilled payoff should be confirmed with `FACT_LOAN_ACCOUNT.PAYOFF_DT_SK`, payment/prepayment events, or `FACT_PAYOFF_QUOTE.FULFILLED_IND = 'Y'`.
- Title/lien rows track perfection and release workflow; use `LIEN_PERFECTED_DT_SK` for perfection and `LIEN_RELEASE_DT_SK` for payoff release.
- Autopay enrollment rows track history; use `FACT_LOAN_ACCOUNT.AUTOPAY_IND` for current penetration and `FACT_AUTOPAY_ENROLLMENT.STATUS_CD` for historical active/suspended/cancelled state.
- Bureau disputes are allegations until resolved; use `CORRECTION_MADE_IND = 'Y'` for confirmed corrections.
- Forecasts are model output; always include `FORECAST_VERSION_CD`, `FORECAST_RUN_DT_SK`, and `SCENARIO_CD` in CECL queries.
