# Origination Context

Use this context for questions about applications, underwriting, approvals, funding, credit tiers, dealer performance, channel mix, FICO/LTV/PTI/DTI, stipulations, exceptions, adverse action, and dealer reserve.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `FACT_LOAN_APPLICATION` | One row per submitted application | Funnel, approval rate, application characteristics, requested terms, borrower credit at application |
| `FACT_CREDIT_DECISION` | One row per decision event per application | Auto/manual decisions, overrides, counter offers, decline reasons, adverse action |
| `FACT_CREDIT_BUREAU_INQUIRY` | One row per bureau pull per application/customer | Bureau score at inquiry, hard/soft pulls, prior BK/repo indicators |
| `FACT_DEALER_RESERVE` | One row per dealer reserve record for a funded application | Dealer markup, buy rate vs contract rate, reserve paid/held/clawed back |
| `FACT_LOAN_ACCOUNT` | One row per funded loan | Booked loan amount, booked APR/rate/term, funded portfolio characteristics |

---

## Business Semantics

Applications and funded accounts are not the same population. Application funnel questions should start from `FACT_LOAN_APPLICATION`; portfolio quality at booking should start from `FACT_LOAN_ACCOUNT`.

Approval includes `Approved`, `Countered`, and `Funded` unless the user says "straight approvals only." Funding/pull-through counts `APPLICATION_STATUS_CD = 'Funded'` or funded records joined to `FACT_LOAN_ACCOUNT`.

Credit tier can appear in both application/decision and booked account tables. For underwriting decision analysis, use the tier from `FACT_CREDIT_DECISION` or `FACT_LOAN_APPLICATION`. For portfolio performance by booked risk, use `FACT_LOAN_ACCOUNT.CREDIT_TIER_SK`.

Dealer reserve is tied to a funded application, not directly to the account by foreign key. Join through `LOAN_APPLICATION_SK`.

---

## Default Date Logic

- Application volume: `FACT_LOAN_APPLICATION.APPLICATION_DT_SK`
- Decision activity: `FACT_CREDIT_DECISION.DECISION_DT_SK`
- Funded loans: `FACT_LOAN_ACCOUNT.FUNDING_DT_SK` or `FACT_LOAN_APPLICATION.FUNDED_DT_SK`
- Dealer reserve: `FACT_DEALER_RESERVE.FUNDED_DT_SK`

---

## Common Metrics

- Approval rate: approved, countered, and funded applications divided by submitted applications.
- Funding rate / pull-through: funded applications divided by approved/countered/funded applications.
- Decline rate: declined applications divided by submitted applications.
- Auto-decision rate: decisions where `DECISION_METHOD_CD = 'Auto'` divided by all decisions.
- Average FICO/LTV/PTI/DTI: use application fields for submitted or approved populations; use account fields for funded-book views.
- Dealer reserve per funded loan: average or sum `DEALER_RESERVE_AMT` from `FACT_DEALER_RESERVE`.
- Time to decision/fund: average `TIME_TO_DECISION_HOURS_NBR` and `TIME_TO_FUND_HOURS_NBR`.

---

## Common Segments

Credit tier, risk category, dealer, dealer group, channel, product, vehicle condition, state, application source, underwriter, decision method, scorecard version, FICO band, LTV band, PTI band, DTI band, and vintage month.

---

## Ambiguity Handling

- "Booked", "originated", and "funded" usually mean funded loans in `FACT_LOAN_ACCOUNT`.
- "Submitted" or "apps" means `FACT_LOAN_APPLICATION`.
- "Approval quality" should include funded and not-yet-funded approvals unless the user asks only for funded loans.
- "Dealer performance" may mean application volume, funding volume, pull-through, reserve, or credit performance. If not specified, show applications, funded loans, approval rate, and funded amount.
