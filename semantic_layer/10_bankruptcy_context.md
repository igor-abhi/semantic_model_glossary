# Bankruptcy Context

Use this context for bankruptcy filing, chapter mix, automatic stay, proof of claim, reaffirmation, trustee payments, discharge, dismissal, conversion, cramdown, cure, and bankruptcy-related losses.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `FACT_BANKRUPTCY` | One row per bankruptcy filing per loan/customer | Filing date, chapter, stay, outcome, cramdown |
| `DIM_BANKRUPTCY_CHAPTER` | One row per chapter | Chapter definitions and characteristics |
| `FACT_PROOF_OF_CLAIM` | One row per proof of claim | Secured/unsecured claim amounts and filing status |
| `FACT_REAFFIRMATION` | One row per reaffirmation agreement | Chapter 7 reaffirmation workflow |
| `FACT_BK_TRUSTEE_PAYMENT` | One row per trustee payment | Chapter 13 plan payments |
| `FACT_DELINQUENCY` | One row per loan per snapshot | Active bankruptcy flag in delinquency population |
| `FACT_CHARGE_OFF` | One row per charge-off | Bankruptcy-related charge-off and loss |

---

## Business Semantics

Bankruptcy changes what collections actions are allowed. If `AUTOMATIC_STAY_IND = 'Y'`, collection contact and repossession should generally stop unless relief from stay is granted.

Chapter 7 is liquidation; reaffirmation is a key outcome. Chapter 13 is a repayment plan; proof of claim and trustee payments are key measures. Chapter mix should use `CHAPTER_CD`.

A bankruptcy filing may occur while a loan is current, delinquent, repossessed, or charged off. Join to account, delinquency, and charge-off facts depending on the question.

Proof of claim, reaffirmation, and trustee payment tables have logical links to both `BANKRUPTCY_SK` and `LOAN_ACCOUNT_SK`. Use `BANKRUPTCY_SK` for case workflow and `LOAN_ACCOUNT_SK` for account-level portfolio joins.

---

## Default Date Logic

- Filing volume: `FACT_BANKRUPTCY.FILING_DT_SK`
- Discharge: `DISCHARGE_DT_SK`
- Dismissal: `DISMISSAL_DT_SK`
- Motion for relief: `MOTION_FOR_RELIEF_FILED_DT_SK`
- Proof of claim: `FACT_PROOF_OF_CLAIM.CLAIM_FILED_DT_SK`
- Proof of claim deadline: `CLAIMS_BAR_DT_SK`
- Reaffirmation sent/signed/filed/approved/rescinded: corresponding `FACT_REAFFIRMATION` date keys
- Trustee payment: `FACT_BK_TRUSTEE_PAYMENT.PAYMENT_DT_SK`

---

## Common Metrics

- Bankruptcy rate: distinct bankrupt loans divided by active account population.
- Chapter mix: filings grouped by `CHAPTER_CD`.
- Active stay count: filings with automatic stay active.
- Proof of claim filing rate: POCs filed divided by eligible Chapter 13 filings.
- Proof of claim timeliness: POCs filed on or before `CLAIMS_BAR_DT_SK` divided by POCs with a bar date.
- Claim allowance rate: `CLAIM_ALLOWED_AMT / TOTAL_CLAIM_AMT`.
- Reaffirmation rate: reaffirmations divided by Chapter 7 filings.
- Reaffirmation approval rate: approved reaffirmations divided by signed or filed reaffirmations.
- Chapter 13 cure/completion rate: discharged/completed outcomes divided by resolved Chapter 13 cases.
- Trustee payment amount: sum trustee payments by month and chapter.
- Trustee plan payment application mix: principal, interest, and arrearage applied amounts as percentages of trustee payments.
- Bankruptcy loss rate: charge-offs with bankruptcy reason/type divided by balance or original amount.

---

## Common Segments

Chapter, case status, outcome, state, credit tier, product, vintage, MOB, attorney, trustee, secured claim amount, cramdown flag, automatic stay flag, motion-for-relief status, and delinquency bucket at filing.

---

## Ambiguity Handling

- "BK" means bankruptcy.
- "Cure" in Chapter 13 means plan completion/discharge unless the user is discussing delinquency cure.
- "Discharged" can refer to bankruptcy discharge or debt charge-off; use the bankruptcy table when the question mentions court/chapter/trustee.
