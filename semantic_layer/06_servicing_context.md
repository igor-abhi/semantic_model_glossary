# Servicing And Payments Context

Use this context for current balances, loan status, scheduled payments, payoff, payment transactions, reversals, fees, autopay, title/lien, rate changes, and historical loan-level balance trends.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `FACT_LOAN_ACCOUNT` | One row per funded loan | Current state, current balance, status, payment amount, active account population |
| `FACT_LOAN_BALANCE` | One row per loan per month-end | Historical balances, MOB, historical DPD, monthly payment efficiency |
| `FACT_ACCOUNT_STATUS_HISTORY` | One row per status change | Status transitions and days in status |
| `FACT_RATE_CHANGE` | One row per rate change | SCRA, modifications, rate corrections |
| `FACT_TITLE_LIEN` | One row per title/lien record | Title status and lien perfection |
| `FACT_PAYMENT` | One row per payment posting | Payment volume, allocation, channels, methods |
| `FACT_PAYMENT_REVERSAL` | One row per payment reversal | NSF, ACH returns, stop payments |
| `FACT_FEE_ASSESSMENT` | One row per fee levy | Late fees, NSF fees, waivers, outstanding fees |
| `FACT_AUTOPAY_ENROLLMENT` | One row per autopay enrollment history record | Enrollment, cancellation, suspension |
| `FACT_PAYOFF_QUOTE` | One row per payoff quote | Payoff request activity and fulfilled quotes |

---

## Business Semantics

Use `FACT_LOAN_ACCOUNT` for "current balance" and `FACT_LOAN_BALANCE` for "balance as of month." The account table contains current-state fields that should not be used for historical reporting.

Payment status matters. For received-payment metrics, filter to cleared payments unless the user asks for pending, returned, reversed, or attempted payments.

Autopay has two meanings:
- Current account flag: `FACT_LOAN_ACCOUNT.AUTOPAY_IND`
- Enrollment history: `FACT_AUTOPAY_ENROLLMENT`

Payoff quote is not a payoff. A true payoff is reflected by account status/payoff date, payment type, or prepayment event depending on the question.

Title and lien records are workflow records. A title request is not lien perfection; use `LIEN_PERFECTED_DT_SK` for perfected liens and `LIEN_RELEASE_DT_SK` for released liens after payoff.

Rate changes are event history. Current rate should come from `FACT_LOAN_ACCOUNT.CURRENT_INTEREST_RATE_PCT`; prior/new rate comparisons and SCRA or modification changes should use `FACT_RATE_CHANGE`.

Some servicing/payment workflow tables have logical join columns in the DDL but no physical FK constraints in `12_foreign_keys.sql`. Treat `LOAN_ACCOUNT_SK`, `PAYMENT_METHOD_SK`, and date keys as intended joins but use `LEFT JOIN` when auditing data quality or orphaned workflow records.

---

## Default Date Logic

- Current servicing: no date join needed unless filtering by current date dimensions.
- Historical balance: `FACT_LOAN_BALANCE.SNAPSHOT_DT_SK`
- Payment posting: `FACT_PAYMENT.PAYMENT_DT_SK`
- Payment effective date: `FACT_PAYMENT.EFFECTIVE_DT_SK`
- Reversal: `FACT_PAYMENT_REVERSAL.REVERSAL_DT_SK`
- Fee assessment: `FACT_FEE_ASSESSMENT.ASSESSMENT_DT_SK`
- Autopay enrollment: `FACT_AUTOPAY_ENROLLMENT.ENROLLMENT_DT_SK`
- Autopay cancellation: `FACT_AUTOPAY_ENROLLMENT.CANCELLATION_DT_SK`
- Payoff quote: `FACT_PAYOFF_QUOTE.QUOTE_GENERATED_DT_SK`
- Payoff quote expiration: `FACT_PAYOFF_QUOTE.GOOD_THROUGH_DT_SK`
- Rate change: `FACT_RATE_CHANGE.CHANGE_DT_SK` or `EFFECTIVE_DT`
- Title request/receipt/perfection/release: corresponding `FACT_TITLE_LIEN` date keys

---

## Common Metrics

- AUM/current principal: sum `CURRENT_PRINCIPAL_BALANCE_AMT` on active accounts.
- Historical AUM: sum `PRINCIPAL_BALANCE_AMT` from `FACT_LOAN_BALANCE`.
- Active accounts: count accounts where `DIM_LOAN_STATUS.CLOSED_IND = 'N'`.
- WAC: balance-weighted `CURRENT_INTEREST_RATE_PCT`.
- Payment amount: sum `TOTAL_PAYMENT_AMT` for cleared payments.
- Payment efficiency: `ACTUAL_PAYMENT_AMT / SCHEDULED_PAYMENT_AMT` from monthly balance snapshots.
- NSF rate: NSF reversals divided by payment postings.
- Fee waiver rate: `FEE_WAIVED_AMT / FEE_AMOUNT_AMT`.
- Autopay penetration: active accounts with `AUTOPAY_IND = 'Y'` divided by active accounts.
- Autopay enrollment rate: accounts enrolled in `FACT_AUTOPAY_ENROLLMENT` during a period divided by eligible active accounts.
- Autopay cancellation/suspension rate: cancelled or suspended enrollment rows divided by active enrollment rows.
- Payoff quote fulfillment rate: fulfilled payoff quotes divided by generated payoff quotes.
- Title perfection rate: liens with `LIEN_PERFECTED_DT_SK IS NOT NULL` divided by title/lien records or funded loans.
- Days to lien perfection: `LIEN_PERFECTED_DT_SK - TITLE_REQUEST_DT_SK` via `DIM_DATE.FULL_DATE`.
- Rate reduction amount: `PRIOR_RATE_PCT - NEW_RATE_PCT` from `FACT_RATE_CHANGE`.
- Fee collection rate: `FEE_PAID_AMT / (FEE_AMOUNT_AMT - FEE_WAIVED_AMT)`.
- Outstanding fee balance: sum `FEE_OUTSTANDING_AMT` from `FACT_FEE_ASSESSMENT`.

---

## Common Segments

Loan status, credit tier, product, state, dealer, channel, vintage, MOB, payment method, payment channel, payment type, fee type, rate change reason, title status, portfolio, pool, and servicer.

---

## Ambiguity Handling

- "Balance" defaults to principal balance unless the user asks for total owed or total balance.
- "Payment rate" is ambiguous; clarify whether they mean payment efficiency, autopay penetration, payment frequency, or delinquency cure.
- "Closed" includes payoff, charge-off, and other closed statuses only if `DIM_LOAN_STATUS` classifies them as closed.
