# Credit Bureau Context

Use this context for Metro 2 tradeline reporting, credit bureau score history, score migration, FCRA disputes, ACDV/e-Oscar disputes, bureau reporting errors, DOFD, account status reporting, and credit score monitoring.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `DIM_CREDIT_BUREAU` | One row per bureau | Equifax, Experian, TransUnion reference and furnisher metadata |
| `FACT_CREDIT_BUREAU_RPT` | One row per loan, bureau, reporting cycle | Metro 2 tradeline reporting, balances, status, DOFD, payment history |
| `FACT_CREDIT_SCORE_HISTORY` | One row per customer score pull | Score trends, score migration, bureau/model comparison |
| `FACT_DISPUTE_MANAGEMENT` | One row per consumer dispute | FCRA disputes, SLA, correction, escalation |
| `FACT_CREDIT_BUREAU_INQUIRY` | One row per origination bureau pull | Application-stage credit inquiry and score |

---

## Business Semantics

Origination bureau inquiry and servicing bureau reporting are different. Use `FACT_CREDIT_BUREAU_INQUIRY` for application decisions and `FACT_CREDIT_BUREAU_RPT` for ongoing tradeline reporting.

Credit bureau reporting is one-to-many by account because each loan can report to multiple bureaus and multiple cycles. Always keep bureau and cycle in the grain when counting tradelines.

Score history is customer-centric and may or may not link to a loan account. Use `LOAN_ACCOUNT_SK` only when the question is loan-specific.

Dispute management is the main table for FCRA operational performance. Corrections are a subset of disputes and should not be treated as all reporting errors unless the user asks for dispute-confirmed errors.

Metro 2 reporting status is separate from consumer dispute outcome. A report can be accepted by a bureau and still later receive a consumer dispute.

---

## Default Date Logic

- Bureau report cycle: `FACT_CREDIT_BUREAU_RPT.REPORT_CYCLE_DT_SK` or `REPORT_CYCLE_YYYYMM`
- Score pull: `FACT_CREDIT_SCORE_HISTORY.SCORE_PULL_DT_SK`
- Dispute received: `FACT_DISPUTE_MANAGEMENT.DISPUTE_RECEIVED_DT_SK`
- Dispute due: `DISPUTE_DUE_DT_SK`
- Dispute resolved: `DISPUTE_RESOLVED_DT_SK`
- Origination inquiry: `FACT_CREDIT_BUREAU_INQUIRY.INQUIRY_DT_SK`

---

## Common Metrics

- Tradelines reported: count rows in `FACT_CREDIT_BUREAU_RPT` by report cycle and bureau.
- Reporting rejection rate: rejected reports divided by submitted reports.
- Resubmission rate: resubmitted reports divided by rejected or submitted reports.
- Bureau reporting error/correction rate: disputes with correction made divided by resolved disputes or reported tradelines, depending on denominator.
- Dispute resolution SLA: disputes resolved on or before due date or within `DAYS_TO_RESOLVE_NBR <= 30`.
- Escalation rate: disputes with `ESCALATED_IND = 'Y'` divided by disputes received.
- Metro 2 update completion rate: disputes with `METRO_2_UPDATE_SENT_IND = 'Y'` divided by corrected disputes.
- Open dispute count: disputes where `DISPUTE_RESOLVED_DT_SK IS NULL`.
- Score migration: score change over time by customer or loan, using `SCORE_CHANGE_NBR` or self-joining score pulls.
- Average score by bureau/model: average FICO or VantageScore grouped by bureau and model version.
- DOFD population: reports with `DATE_OF_FIRST_DELINQUENCY_DT_SK` populated.

---

## Common Segments

Bureau, report cycle, report status, rejection reason, account status, payment rating, compliance condition, ECOA code, dispute type, dispute channel, investigation result, correction flag, score model, score pull reason, credit tier, MOB, state, product, and delinquency bucket via account/delinquency joins.

---

## Ambiguity Handling

- "Bureau" can mean Equifax, Experian, or TransUnion; group by `DIM_CREDIT_BUREAU.BUREAU_CD` when unspecified.
- "Credit score" defaults to FICO unless the user asks for VantageScore.
- "Credit reporting accuracy" should use dispute/correction outcomes unless the user provides an external audit table, which this model does not contain.
- "Tradeline count" should count bureau-cycle rows, not distinct loans, unless the user asks for accounts reported to at least one bureau.
