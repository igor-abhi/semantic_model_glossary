# Regulatory And Compliance Context

Use this context when user questions mention compliance, fair lending, adverse action, ECOA, FCRA, Metro 2, disputes, credit bureau reporting, SCRA, FDCPA, bankruptcy stay, usury, deficiency, redemption, CPI, notices, or audit controls.

---

## Core Tables And Fields

| Area | Tables | Key Fields |
|---|---|---|
| Adverse action / ECOA | `FACT_CREDIT_DECISION` | `ADVERSE_ACTION_IND`, `ADVERSE_ACTION_SENT_DT_SK`, decline reasons, `ECOA_CODE_CD` |
| Credit bureau / FCRA | `FACT_CREDIT_BUREAU_RPT`, `FACT_DISPUTE_MANAGEMENT`, `DIM_CREDIT_BUREAU` | Report cycle, Metro 2 fields, dispute dates, correction flags |
| SCRA | `FACT_DELINQUENCY`, `FACT_RATE_CHANGE` | `MILITARY_SCRA_IND`, rate change reason, prior/new rate |
| FDCPA contact controls | `FACT_COLLECTION_ACTIVITY` | `ACTIVITY_TIME_TM`, contact channel/type, contact party |
| Bankruptcy stay | `FACT_BANKRUPTCY`, `FACT_COLLECTION_ACTIVITY`, `FACT_REPOSSESSION` | `AUTOMATIC_STAY_IND`, motion for relief, collection/repo activity dates |
| State lending/repo rules | `DIM_GEOGRAPHY`, `FACT_REPOSSESSION` | usury cap, deficiency allowed, redemption period, notices |
| Insurance/CPI | `FACT_INSURANCE_POLICY`, `FACT_CPI_MONITORING`, `FACT_INSURANCE_CLAIM` | CPI forced flag, lapse monitoring, claim dates |
| Title/lien | `FACT_TITLE_LIEN`, `DIM_GEOGRAPHY` | lien perfection, lien release, title issue, state |
| Payoff servicing | `FACT_PAYOFF_QUOTE`, `FACT_LOAN_ACCOUNT`, `FACT_TITLE_LIEN` | payoff quote, fulfilled payoff, lien release |

---

## Compliance Semantics

Compliance questions are usually about exceptions, timeliness, prohibited activity, rate caps, notice completion, or reporting accuracy. Always identify the required population and deadline before writing a metric.

This semantic layer provides analytical context, not legal advice. Answers should frame results as reporting logic based on available fields.

---

## Common Metrics

- Adverse action timeliness: adverse action notices sent within the required window after decision/decline.
- FCRA dispute resolution SLA: disputes resolved within 30 days unless the user specifies a 45-day window.
- Bureau correction rate: disputes where `CORRECTION_MADE_IND = 'Y'` divided by resolved disputes.
- SCRA rate-cap compliance: active SCRA accounts with current/new rate at or below applicable cap.
- FDCPA contact-window review: collection activities grouped by `ACTIVITY_TIME_TM`, state/time zone, and contact type.
- Bankruptcy stay exception count: collection or repo activity after filing while automatic stay is active and no relief date exists.
- Repo notice completion: repossessions with required NOI or pre-repo notice dates populated before sale.
- Deficiency eligibility: post-sale deficiencies in states where `DEFICIENCY_ALLOWED_IND = 'Y'`.
- Lien perfection timeliness: liens perfected within a policy-defined day threshold after title request or funding.
- Lien release timeliness: liens released within a policy-defined day threshold after payoff.
- CPI notice completion: CPI monitoring records with required notice dates before force placement.

---

## Date Logic

- ECOA/adverse action: decision date and adverse action sent date.
- FCRA disputes: received, resolved, and report cycle dates.
- Metro 2 reporting: `REPORT_CYCLE_DT_SK` and `REPORT_CYCLE_YYYYMM`.
- FDCPA contact: collection activity date and time.
- Bankruptcy stay: filing date through relief/dismissal/discharge date.
- Repossession notices: notice dates before sale/redemption deadlines.
- Title/lien: title request, title received, lien perfected, and lien release dates.
- CPI: lapse, notice, and force-place dates.

---

## Ambiguity Handling

- "Compliance exceptions" should return counts and examples by rule area if the user does not specify one.
- "Dispute rate" usually means disputes divided by reported tradelines, not disputes divided by all accounts.
- "Bureau reporting" refers to post-origination tradeline reporting; origination bureau pulls are in `FACT_CREDIT_BUREAU_INQUIRY`.
- "Regulatory state" should use borrower/account `STATE_CD` and enrich with `DIM_GEOGRAPHY`.
