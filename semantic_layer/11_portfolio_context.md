# Portfolio Performance Context

Use this context for executive dashboards, AUM, active accounts, originations, payoff, prepayment, CPR/SMM, delinquency rates, loss rates, vintage curves, concentration risk, and CECL forecasts.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `FACT_PORTFOLIO_SNAPSHOT` | One row per month-end portfolio segment | Fast dashboard KPIs and standard segment reporting |
| `FACT_VINTAGE_PERFORMANCE` | One row per vintage, MOB, product/tier/channel | Vintage curves and cohort performance |
| `FACT_PREPAYMENT` | One row per prepayment/payoff event | Account-level prepayment analysis |
| `FACT_LOSS_FORECAST` | One row per forecast run, period, segment, scenario | CECL, PD/LGD/EAD, reserve coverage |
| `FACT_LOAN_BALANCE` | One row per loan per month-end | Custom historical balance and delinquency drilldowns |
| `FACT_LOAN_ACCOUNT` | One row per funded loan | Current portfolio and booked population |

---

## Business Semantics

`FACT_PORTFOLIO_SNAPSHOT` is pre-aggregated. It is the preferred table for standard monthly dashboards by portfolio, product, credit tier, state, channel, and vehicle condition. Do not join it to account-level tables unless the user asks for reconciliation or custom drilldown.

`FACT_VINTAGE_PERFORMANCE` is the preferred table for vintage curves. It already aligns cohorts by months seasoned, so different origination months can be compared at the same MOB.

CECL forecasts are scenario- and version-dependent. Always filter or group by `FORECAST_VERSION_CD`, `FORECAST_RUN_DT_SK`, and `SCENARIO_CD` when answering forecast questions.

Forecast tables are not actuals. Compare `FACT_LOSS_FORECAST` to historical loss tables only when the user asks for model back-testing, forecast variance, or actual-vs-expected performance.

---

## Default Date Logic

- Portfolio snapshot: `SNAPSHOT_DT_SK` or `SNAPSHOT_MONTH_YYYYMM`
- Vintage observation: `PERFORMANCE_MONTH_YYYYMM`
- Vintage cohort: `VINTAGE_MONTH_YYYYMM`
- Prepayment event: `PREPAYMENT_DT_SK`
- Forecast run: `FORECAST_RUN_DT_SK`
- Forecast period: `FORECAST_PERIOD_YYYYMM`

---

## Common Metrics

- AUM: `TOTAL_PRINCIPAL_BALANCE_AMT` from portfolio snapshots or sum current/historical principal balance.
- Active account count: `ACTIVE_ACCOUNT_CNT`.
- New originations: `NEW_ORIGINATIONS_CNT` and `NEW_ORIGINATIONS_AMT`.
- Weighted average rate/FICO/LTV/PTI: pre-computed weighted fields in portfolio snapshot.
- Delinquency rates: pre-computed 30/60/90 count and balance rates.
- Gross/net loss rate: pre-computed loss rates in portfolio snapshot.
- CPR/SMM: pre-computed in portfolio snapshot or account-level prepayment fields.
- Cumulative net loss: `CUMULATIVE_NET_LOSS_RATE_PCT` in vintage performance.
- CECL/ECL: `EXPECTED_CREDIT_LOSS_AMT` from loss forecast.
- Reserve coverage: expected credit loss divided by forecast balance.
- Forecast net loss: computed `FORECAST_NET_LOSS_AMT`, or `FORECAST_GROSS_LOSS_AMT - FORECAST_RECOVERY_AMT`.
- Scenario lift: adverse or severely adverse ECL divided by base ECL for the same forecast version/run/period/segment.
- Forecast variance: actual net charge-off less forecast net loss for the same performance period and segment.
- Concentration share: segment balance divided by total portfolio balance.

---

## Common Segments

Portfolio, product, credit tier, state, channel, vehicle condition, vintage, MOB, scenario, forecast version, forecast period, pool, servicer, and dealer if using account-level tables.

---

## Ambiguity Handling

- "Portfolio performance" defaults to AUM, active accounts, 30+ delinquency, NCO rate, CPR, and new originations.
- "Vintage" means funding cohort month unless the user says model vintage or forecast version.
- "Loss forecast" and "CECL" should use `FACT_LOSS_FORECAST`, not historical charge-off tables.
- "Scenario" defaults to `Base` only when the user does not ask for stress, adverse, severe, or comparison.
