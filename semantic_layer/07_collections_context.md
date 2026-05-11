# Delinquency And Collections Context

Use this context for DPD, delinquency buckets, roll rates, collection queues, collector productivity, right-party contact, promises to pay, loss mitigation, deferrals, modifications, skip tracing, SCRA, and disaster flags.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `FACT_DELINQUENCY` | One row per loan per snapshot date | DPD, buckets, queue assignment, active PTP/mod/BK/repo/skip flags |
| `DIM_COLLECTION_QUEUE` | One row per queue | Queue category, DPD range, priority |
| `FACT_COLLECTION_ACTIVITY` | One row per contact/action | Calls, letters, SMS, RPC, dispositions, collector activity |
| `FACT_PROMISE_TO_PAY` | One row per PTP arrangement | Kept/broken promises, promised amount, outcome |
| `FACT_LOSS_MITIGATION` | One row per arrangement | Deferrals, extensions, rate reductions, modifications, hardship reason |
| `FACT_SKIP_TRACE` | One row per trace action | Locate attempts, skip trace cost and results |
| `FACT_LOAN_BALANCE` | One row per loan per month-end | Simple historical DPD and balance reporting |

---

## Business Semantics

DPD is the primary delinquency measure. Use these buckets unless the user provides a custom cut:
- Current: 0 DPD
- 1-29: early delinquency
- 30-59: reportable delinquency
- 60-89: mid-stage delinquency
- 90-119: late-stage delinquency
- 120+: severe delinquency
- CO: charged off

For collections operations, use `FACT_DELINQUENCY` plus `FACT_COLLECTION_ACTIVITY`, not just `FACT_LOAN_BALANCE`. For portfolio delinquency rates, balance-weighted rates are usually preferred.

PTP kept rate should use final PTP statuses only. Exclude pending PTPs unless the user asks for open promises.

Roll rates require two comparable snapshots and the same loan population. The denominator is loans in the starting bucket in the prior snapshot.

---

## Default Date Logic

- Delinquency snapshot: `FACT_DELINQUENCY.SNAPSHOT_DT_SK`
- Collection activity: `FACT_COLLECTION_ACTIVITY.ACTIVITY_DT_SK`
- PTP created: `FACT_PROMISE_TO_PAY.PTP_CREATED_DT_SK`
- PTP promised date: `FACT_PROMISE_TO_PAY.PROMISE_DT_SK`
- Loss mitigation request: `FACT_LOSS_MITIGATION.REQUEST_DT_SK`
- Skip trace: `FACT_SKIP_TRACE.TRACE_DT_SK`

---

## Common Metrics

- 30+/60+/90+ delinquency rate: delinquent balance or count divided by active balance or count.
- Roll rate: loans moving from one bucket to a worse bucket in the next snapshot divided by starting-bucket loans.
- Contact rate: right-party contacts divided by all collection attempts.
- PTP rate: PTP dispositions divided by right-party contacts.
- PTP kept rate: kept PTPs divided by kept, broken, partial, and expired PTPs.
- Collector productivity: activity count per collector per workday.
- Deferral/modification rate: approved arrangements divided by active or delinquent accounts.
- Skip locate rate: traces with new address/phone/employer or `TRACE_RESULT_CD = 'Located'` divided by trace attempts.
- Skip trace cost per located borrower: sum `COST_AMT` divided by located trace results.
- Loss mitigation approval rate: approved arrangements divided by requested arrangements.
- Loss mitigation default rate: arrangements with `ARRANGEMENT_STATUS_CD = 'Defaulted'` divided by resolved arrangements.

---

## Common Segments

DPD bucket, contractual bucket, queue, collector, activity type, contact result, disposition, channel, credit tier, product, state, vintage, MOB, hardship reason, SCRA flag, bankruptcy flag, repo flag, skip flag, and natural disaster flag.

---

## Ambiguity Handling

- "Collections performance" defaults to contact rate, PTP rate, PTP kept rate, and collector activity volume.
- "Delinquency" defaults to 30+ DPD unless the user names another bucket.
- "Cure" means movement from delinquent to current or lower DPD in a later snapshot; define the cure window in the answer if the user omits it.
- "Skip trace success" can mean located, new address, new phone, or new employer. Default to `TRACE_RESULT_CD = 'Located'` and mention the definition.
