# Charge-Off And Recovery Context

Use this context for gross loss, net charge-off, recovery, severity, deficiency balance, charged-off debt sale, recovery expense, agency performance, and post-charge-off liquidation.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `FACT_CHARGE_OFF` | One row per charged-off loan | Gross charge-off, charge-off reason, CO date, original amount, severity denominator |
| `FACT_RECOVERY` | One row per recovery transaction | Gross and net recoveries, recovery channel/type, months since charge-off |
| `FACT_RECOVERY_EXPENSE` | One row per recovery expense | Legal, repo, skip, court, vendor expenses |
| `FACT_PORTFOLIO_SALE` | One row per charged-off debt sale record | Debt buyer sale proceeds and sale rate |
| `FACT_PORTFOLIO_SNAPSHOT` | One row per month/segment aggregate | Pre-computed gross and net loss rates |
| `FACT_VINTAGE_PERFORMANCE` | One row per vintage/MOB/segment | Cumulative loss curves |

---

## Business Semantics

There is at most one charge-off row per loan. Recoveries and expenses are one-to-many after charge-off, so aggregate them to `CHARGE_OFF_SK` before joining to charge-off rows.

Gross loss is charge-off amount before recovery. Net loss is charge-off amount less recoveries; use net recovery when expenses should be deducted. Severity uses original loan amount unless the user asks for balance-at-default severity.

Debt portfolio sale proceeds are a form of recovery if the question asks for total liquidation proceeds. Keep them separate if the user asks for post-sale recovery or agency recovery.

Recovery expenses and portfolio sale rows contain `LOAN_ACCOUNT_SK` as logical account links in addition to `CHARGE_OFF_SK`. Aggregate them to charge-off grain before combining with `FACT_CHARGE_OFF`.

---

## Default Date Logic

- Charge-off volume/loss: `FACT_CHARGE_OFF.CHARGE_OFF_DT_SK`
- Recovery: `FACT_RECOVERY.RECOVERY_DT_SK`
- Recovery expense: `FACT_RECOVERY_EXPENSE.EXPENSE_DT_SK`
- Debt sale: `FACT_PORTFOLIO_SALE.SALE_DT_SK`
- Vintage curve: `FACT_VINTAGE_PERFORMANCE.PERFORMANCE_MONTH_YYYYMM` and `MONTHS_SEASONED_NBR`

---

## Common Metrics

- Gross charge-off: sum `TOTAL_CHARGED_OFF_AMT` or `PRINCIPAL_CHARGED_OFF_AMT` if the user asks principal-only.
- Net charge-off: gross charge-off less recovery amount.
- Net loss rate: annualized net charge-off divided by average portfolio balance.
- Recovery rate: cumulative recovery divided by total charged-off amount.
- Net recovery rate: net recovery after direct expenses divided by total charged-off amount.
- Recovery expense ratio: recovery expenses divided by gross or net recovery amount.
- Severity: net loss divided by original loan amount.
- Sale rate: `SALE_PRICE_AMT / FACE_VALUE_AMT`.
- Portfolio sale proceeds: sum `SALE_PRICE_AMT`; face value is `FACE_VALUE_AMT`.
- Months to recovery: average `MONTHS_SINCE_CHARGE_OFF_NBR`.

---

## Common Segments

Charge-off reason/type, charged-off-to, agency, recovery type, recovery channel, credit tier, vintage, MOB at CO, state, product, vehicle repossessed flag, bankruptcy pending flag, prior deferrals, prior modifications, FICO at CO, portfolio, and dealer/channel via `FACT_LOAN_ACCOUNT`.

---

## Ambiguity Handling

- "Losses" usually means net charge-offs for portfolio reporting; state if gross charge-off is used.
- "Recovery" usually means cash collected after charge-off; include repo sale, GAP, insurance, trustee, garnishment, and portfolio-sale proceeds only when consistent with the question.
- "NCO rate" is annualized unless the user asks for cumulative or monthly rate.
