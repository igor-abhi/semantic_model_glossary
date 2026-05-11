# Auto Finance Analytics — Business Glossary

Canonical definitions for all business terms used in this data warehouse. When a user query uses any of these terms, map them to the corresponding table columns using the definitions below.

---

## Loan Lifecycle Terms

**Account** — A funded auto loan. Stored in `FACT_LOAN_ACCOUNT`. Every other domain fact table links back to this via `LOAN_ACCOUNT_SK`.

**Application** — A credit application submitted by a dealer or borrower before a funding decision. Stored in `FACT_LOAN_APPLICATION`. Status values: `Pending`, `Approved`, `Declined`, `Countered`, `Withdrawn`, `Funded`.

**Booking / Funding** — The event when an approved loan is disbursed (money sent to dealer). Date: `FACT_LOAN_ACCOUNT.FUNDING_DT_SK`. Amount: `ORIGINAL_LOAN_AMOUNT_AMT`.

**Maturity** — The scheduled end date of a loan when all payments are expected to be complete. `FACT_LOAN_ACCOUNT.MATURITY_DT_SK` (original), `CURRENT_MATURITY_DT_SK` (adjusted for deferrals).

**Payoff** — When a borrower pays the entire remaining balance before maturity. Date: `FACT_LOAN_ACCOUNT.PAYOFF_DT_SK`. Loan status becomes Closed.

**Vintage** — The cohort of loans funded in a given month. Stored as `VINTAGE_MONTH_YYYYMM` (integer, e.g., `202401` = January 2024). Used to compare performance of loan cohorts at the same age.

**MOB (Months on Book)** — The age of a loan in months since funding. `FACT_LOAN_BALANCE.MONTHS_ON_BOOK_NBR`. Used for vintage curve analysis.

---

## Borrower & Credit Terms

**Borrower / Primary Borrower** — The main obligor on the loan. `DIM_CUSTOMER` linked via `BORROWER_CUST_SK`.

**Co-Borrower** — A secondary obligor (joint applicant). `DIM_CUSTOMER` linked via `COBORROWER_CUST_SK`. May be NULL.

**FICO Score** — Credit score from Fair Isaac Corporation. Stored at origination: `FACT_LOAN_APPLICATION.BORROWER_FICO_SCORE_NBR`. Historical scores: `FACT_CREDIT_SCORE_HISTORY.FICO_SCORE_NBR`. Range: 300–850.

**Credit Tier** — Internal risk classification (A+, A, B, C, D, E, F). Defined in `DIM_CREDIT_TIER`. Higher tiers (A+, A) = better credit quality. Subprime tiers (D, E, F) = higher expected losses.

**Risk Category** — Broader credit segment: Super Prime, Prime, Near-Prime, Subprime, Deep Subprime. Stored in `DIM_CREDIT_TIER.RISK_CATEGORY_CD`.

**DTI (Debt-to-Income)** — Monthly total debt obligations divided by monthly gross income. Stored as percentage in `FACT_LOAN_APPLICATION.DEBT_TO_INCOME_PCT`. Lower is better (max allowed in `DIM_CREDIT_TIER.MAX_DTI_PCT`).

**PTI (Payment-to-Income)** — Monthly auto loan payment divided by monthly gross income. `FACT_LOAN_APPLICATION.PAYMENT_TO_INCOME_PCT`. Key affordability metric. Max allowed: `DIM_CREDIT_TIER.MAX_PTI_PCT`.

**LTV (Loan-to-Value)** — Loan amount divided by vehicle value, expressed as percentage. Origination: `FACT_LOAN_APPLICATION.LOAN_TO_VALUE_PCT`. Current: `FACT_LOAN_ACCOUNT.CURRENT_LTV_PCT`. Higher LTV = more collateral risk.

---

## Vehicle Terms

**New Vehicle** — `VEHICLE_CONDITION_CD = 'New'`. Typically higher loan amounts, lower rates.

**Used Vehicle** — `VEHICLE_CONDITION_CD = 'Used'`. Higher rates, lower book values.

**CPO (Certified Pre-Owned)** — `VEHICLE_CONDITION_CD = 'CPO'`. Manufacturer-certified used vehicles.

**VIN** — 17-character Vehicle Identification Number. Unique identifier for each vehicle. `DIM_VEHICLE.VIN`.

**MSRP** — Manufacturer Suggested Retail Price. `DIM_VEHICLE.MSRP_AMT`.

**NADA / KBB / Black Book** — Vehicle valuation guides. NADA = National Automobile Dealers Association. KBB = Kelley Blue Book. Black Book = wholesale auction values. All stored in `DIM_VEHICLE`.

**Book Value** — Current estimated vehicle market value. Used in LTV calculations and at repossession/auction.

---

## Origination Terms

**Buy Rate** — The interest rate the lender offers to the dealer. `FACT_LOAN_APPLICATION.BUY_RATE_PCT`, `FACT_DEALER_RESERVE.BUY_RATE_PCT`.

**Contract Rate** — The interest rate the customer actually pays. Equals buy rate + dealer markup. `FACT_DEALER_RESERVE.CONTRACT_RATE_PCT`.

**APR** — Annual Percentage Rate (Regulation Z). Includes fees; always >= contract rate. `FACT_LOAN_ACCOUNT.APR_PCT`.

**Dealer Reserve / Dealer Participation** — The difference between the contract rate and the buy rate, paid to the dealer as compensation. `FACT_DEALER_RESERVE.DEALER_RESERVE_AMT`. Also called "rate spread" or "dealer markup."

**Clawback** — Recovery of dealer reserve when a loan pays off or charges off within the clawback period. `FACT_DEALER_RESERVE.CLAWBACK_AMOUNT_AMT`, `CLAWBACK_PERIOD_MONTHS_NBR`.

**Stipulation / Stip** — A condition required to fund a loan (e.g., proof of income, proof of insurance). `FACT_LOAN_APPLICATION.STIPULATIONS_CNT`, `STIP_CLEARED_CNT`.

**Exception** — An approved deviation from standard credit policy. `FACT_CREDIT_DECISION.EXCEPTION_IND`, `EXCEPTION_REASON_TXT`.

**Auto Decision** — Loan approved or declined automatically by credit scoring system without human review. `FACT_CREDIT_DECISION.DECISION_METHOD_CD = 'Auto'`.

**Adverse Action** — A formal denial notice required by ECOA/FCRA when credit is declined. `FACT_CREDIT_DECISION.ADVERSE_ACTION_IND`, `ADVERSE_ACTION_SENT_DT_SK`. Must be sent within 30 days.

**Counter Offer** — A modified approval (different amount, rate, or term than requested). `FACT_CREDIT_DECISION.DECISION_CD = 'Countered'`.

**F&I Products (Finance & Insurance)** — Products sold by the dealer's F&I office and financed into the loan: GAP insurance, extended warranties, credit life, etc. `FACT_LOAN_APPLICATION.BACKEND_PRODUCT_AMT`.

---

## Payment Terms

**Scheduled Payment** — The regular monthly payment amount due per contract. `FACT_LOAN_ACCOUNT.CURRENT_PAYMENT_AMT`.

**Curtailment** — An additional principal-only payment that reduces the balance faster than scheduled. `FACT_PAYMENT.PAYMENT_TYPE_CD = 'Curtailment'`.

**NSF (Non-Sufficient Funds)** — A returned payment due to insufficient bank account funds. `FACT_PAYMENT_REVERSAL.REVERSAL_REASON_CD = 'NSF'`. Triggers `NSF_FEE_ASSESSED_AMT`.

**ACH** — Automated Clearing House electronic bank transfer. The primary electronic payment method. `DIM_PAYMENT_METHOD.PAYMENT_METHOD_CATEGORY_CD = 'ACH'`.

**Autopay** — Recurring automatic payment via ACH. `FACT_LOAN_ACCOUNT.AUTOPAY_IND = 'Y'`. Enrollment details in `FACT_AUTOPAY_ENROLLMENT`.

**Payoff Quote** — A statement of the exact amount needed to pay off the loan on a specific date. `FACT_PAYOFF_QUOTE`. Includes per diem (`PER_DIEM_AMT`) for accruing interest.

**Late Charge / Late Fee** — Fee assessed when payment is received after the grace period. `FACT_FEE_ASSESSMENT.FEE_TYPE_CD = 'Late Charge'`.

**Suspense** — Payment funds held temporarily when the amount is insufficient to satisfy a full payment. `FACT_PAYMENT.SUSPENSE_AMT`.

---

## Delinquency Terms

**DPD (Days Past Due)** — Number of days since the oldest unpaid payment was due. The primary delinquency measure. `FACT_DELINQUENCY.DAYS_PAST_DUE_NBR`, `FACT_LOAN_ACCOUNT.DAYS_PAST_DUE_NBR`.

**DPD Bucket** — Grouping of DPD into standard reporting buckets:
- `Current` = 0 DPD
- `1-29` = 1–29 DPD (early delinquency)
- `30-59` = 30–59 DPD (first bucket)
- `60-89` = second bucket
- `90-119` = third bucket
- `120+` = severely delinquent
- `CO` = charged off

**Contractual Bucket** — Number of missed payments (0, 1, 2, 3, 4+). Complementary to DPD buckets.

**Roll Rate** — The percentage of loans in one DPD bucket that move ("roll") to a worse bucket in the next period. A key leading indicator of loss.

**PTP (Promise to Pay)** — A commitment by a borrower to pay on a specific date. Stored in `FACT_PROMISE_TO_PAY`. Status: `Pending`, `Kept`, `Broken`, `Partial`, `Expired`. **PTP Kept Rate** = Kept / (Kept + Broken + Partial + Expired).

**RPC (Right Party Contact)** — Successfully reaching the actual borrower (not voicemail, wrong number, etc.). `FACT_COLLECTION_ACTIVITY.CONTACT_RESULT_CD = 'Right Party Contact'`.

**Skip** — A borrower who has moved without notifying the lender and cannot be located. `FACT_DELINQUENCY.SKIP_IND = 'Y'`.

**Loss Mitigation** — Programs to help delinquent borrowers avoid default: deferrals, extensions, rate reductions, modifications, forbearance. `FACT_LOSS_MITIGATION.ARRANGEMENT_TYPE_CD`.

**Deferral** — Moving missed payments to the end of the loan term to bring the account current. `ARRANGEMENT_TYPE_CD = 'Deferral'`.

**Modification** — A permanent change to loan terms (rate, payment, term). `ARRANGEMENT_TYPE_CD = 'Modification'` or `'Rate Reduction'` or `'Term Extension'`.

**SCRA** — Servicemembers Civil Relief Act. Active duty military members are entitled to a 6% interest rate cap and other protections. `FACT_DELINQUENCY.MILITARY_SCRA_IND`.

---

## Charge-off & Recovery Terms

**Charge-off (CO)** — Writing off an uncollectible loan balance as a loss. Standard trigger: 120 DPD. `FACT_CHARGE_OFF`. The charged-off amount: `PRINCIPAL_CHARGED_OFF_AMT`.

**Gross Loss** — The total principal charged off before any recovery. Also called "gross charge-off."

**Recovery** — Cash collected after a loan has been charged off. `FACT_RECOVERY.RECOVERY_AMOUNT_AMT`.

**Net Loss / NCO (Net Charge-off)** — Gross charge-offs minus recoveries. `Net Loss = Gross Loss - Recovery`.

**Gross Loss Rate** — Annualized gross charge-offs divided by average portfolio balance. `FACT_PORTFOLIO_SNAPSHOT.GROSS_LOSS_RATE_PCT`.

**Net Loss Rate (NCO Rate)** — Annualized net charge-offs / average balance. The primary credit loss KPI. `FACT_PORTFOLIO_SNAPSHOT.NET_LOSS_RATE_PCT`.

**Severity** — Loss Given Default — the percentage of the original loan amount that was lost net of recovery. `Severity = Net Loss / Original Balance`.

**Deficiency Balance** — The remaining debt owed after selling the repossessed vehicle. `Balance - Net Auction Proceeds`. `FACT_CHARGE_OFF.DEFICIENCY_BALANCE_AMT`.

**Portfolio Sale** — Selling a pool of charged-off debt to a third-party debt buyer at a discount. `FACT_PORTFOLIO_SALE`. The price is expressed as cents-on-the-dollar (`SALE_RATE_PCT`).

---

## Repossession Terms

**Repo / Repossession** — The lender takes back the vehicle when the borrower defaults. `FACT_REPOSSESSION`.

**Involuntary Repo** — The lender reclaims the vehicle without borrower cooperation. `REPO_TYPE_CD = 'Involuntary'`.

**Voluntary Surrender** — The borrower returns the vehicle voluntarily. `REPO_TYPE_CD = 'Voluntary'`.

**Redemption** — The borrower reclaims the vehicle after repossession by paying all past-due amounts. `FACT_REPOSSESSION.REDEEMED_DT_SK`. Must be allowed within the `REDEMPTION_DEADLINE_DT_SK`.

**Notice of Intent to Sell (NOI)** — Required pre-sale notice to the borrower before auctioning the repossessed vehicle. `NOTICE_OF_INTENT_SENT_DT_SK`.

**Deficiency Allowed** — Whether the state allows the lender to pursue the borrower for any remaining balance after selling the vehicle. `DIM_GEOGRAPHY.DEFICIENCY_ALLOWED_IND`.

**Repo Cycle Time** — Days from repossession order to vehicle sale. `FACT_REPOSSESSION.TOTAL_REPO_CYCLE_DAYS_NBR`.

---

## Bankruptcy Terms

**Chapter 7** — Liquidation bankruptcy. Debts can be discharged. Lender typically repossesses or negotiates reaffirmation. `DIM_BANKRUPTCY_CHAPTER.CHAPTER_CD = '7'`.

**Chapter 13** — Reorganization/wage-earner plan. Borrower keeps assets and repays debts over 3–5 years via trustee. `CHAPTER_CD = '13'`.

**Automatic Stay** — Immediate protection from all collection activity upon BK filing. Lender cannot call, send letters, or repossess without relief. `FACT_BANKRUPTCY.AUTOMATIC_STAY_IND = 'Y'`.

**Motion for Relief from Stay** — Court motion filed by the lender to be allowed to repossess the vehicle despite the automatic stay. `MOTION_FOR_RELIEF_FILED_DT_SK`.

**Cramdown** — Court-ordered reduction of the secured claim to the vehicle's current market value (allowed in Ch. 13). `FACT_BANKRUPTCY.CRAMDOWN_IND = 'Y'`, `CRAMDOWN_VALUE_AMT`.

**Reaffirmation** — Ch. 7 agreement by the borrower to remain personally liable on the debt as if no bankruptcy occurred. `FACT_REAFFIRMATION`.

**POC (Proof of Claim)** — Document the lender files with the court asserting the amount owed. Required in Ch. 13. `FACT_PROOF_OF_CLAIM`.

**Discharge** — Court order eliminating the borrower's personal liability. `FACT_BANKRUPTCY.DISCHARGE_DT_SK`.

**Trustee Payment** — Monthly plan payment the borrower makes to the BK trustee, who distributes to creditors in Ch. 13. `FACT_BK_TRUSTEE_PAYMENT`.

---

## Insurance Terms

**GAP (Guaranteed Asset Protection)** — Covers the difference between the loan balance and the insurance settlement when a vehicle is totaled or stolen. `DIM_INSURANCE_TYPE.INSURANCE_TYPE_CD = 'GAP'`.

**CPI (Collateral Protection Insurance)** — Lender-placed insurance when the borrower lets their own insurance lapse. Force-placed by lender. `INSURANCE_TYPE_CD = 'CPI'`, `FACT_INSURANCE_POLICY.CPI_FORCED_IND`.

**Total Loss** — Vehicle is declared a total loss (repair cost exceeds value). Triggers GAP claim. `FACT_INSURANCE_CLAIM.TOTAL_LOSS_IND = 'Y'`.

**ACV (Actual Cash Value)** — The market value of the vehicle at the time of loss, used by the primary insurer to calculate the settlement. `FACT_INSURANCE_CLAIM.VEHICLE_ACV_AMT`.

**GAP Claim** — A claim filed with the GAP insurer for the difference: `Loan Balance at Loss - ACV Settlement = GAP Benefit`. `FACT_INSURANCE_CLAIM.GAP_CLAIM_AMOUNT_AMT`.

---

## Credit Bureau Terms

**Metro 2** — The standard data format for credit reporting to the three major bureaus (Equifax, Experian, TransUnion). `FACT_CREDIT_BUREAU_RPT` stores Metro 2 fields.

**DOFD (Date of First Delinquency)** — The date a payment was first missed and never brought current. Critical for credit score calculation and bureau reporting. `FACT_CREDIT_BUREAU_RPT.DATE_OF_FIRST_DELINQUENCY_DT_SK`.

**Tradeline** — A borrower's account as reported to the credit bureaus. One tradeline per loan per bureau.

**FCRA (Fair Credit Reporting Act)** — Federal law governing credit reporting. Disputes must be investigated and resolved within 30–45 days. `FACT_DISPUTE_MANAGEMENT`.

**ACDV** — Automated Credit Dispute Verification — electronic dispute format used between bureaus and furnishers. `FACT_DISPUTE_MANAGEMENT.DISPUTE_CHANNEL_CD`.

---

## Portfolio Terms

**AUM (Assets Under Management)** — Total outstanding principal balance of the loan portfolio. Sum of `FACT_LOAN_BALANCE.PRINCIPAL_BALANCE_AMT` at month-end.

**CPR (Conditional Prepayment Rate)** — Annualized rate at which loans prepay. `FACT_PORTFOLIO_SNAPSHOT.CPR_PCT`. Higher CPR = faster paydown.

**SMM (Single Monthly Mortality)** — Monthly prepayment rate (non-annualized). `SMM = 1 - (1 - CPR)^(1/12)`.

**CECL (Current Expected Credit Loss)** — ASC 326 accounting standard requiring lenders to recognize lifetime expected losses at origination. `FACT_LOSS_FORECAST` stores CECL projections. Components: PD (Probability of Default), LGD (Loss Given Default), EAD (Exposure at Default). `ECL = PD × LGD × EAD`.

**Vintage Curve** — A chart showing cumulative net loss rate (y-axis) vs. months on book (x-axis) for each origination cohort. Derived from `FACT_VINTAGE_PERFORMANCE`.

**Concentration Risk** — Overexposure to a single dealer, state, credit tier, or product. Identified via FACT_PORTFOLIO_SNAPSHOT grouped by CREDIT_TIER_SK, STATE_CD, etc.

**Pool / ABS Pool** — A securitized pool of auto loans sold to investors. `FACT_LOAN_ACCOUNT.POOL_CD`.

---

## Regulatory Terms

**ECOA (Equal Credit Opportunity Act)** — Prohibits credit discrimination. Adverse action notices must be sent within 30 days of denial. `FACT_CREDIT_DECISION.ADVERSE_ACTION_SENT_DT_SK`.

**TILA / Reg Z** — Truth in Lending Act / Regulation Z. Requires disclosure of APR. `FACT_LOAN_ACCOUNT.APR_PCT`.

**FDCPA** — Fair Debt Collection Practices Act. Limits contact times and methods. `FACT_COLLECTION_ACTIVITY.ACTIVITY_TIME_TM` tracks contact time for compliance.

**Usury Cap** — State maximum interest rate. `DIM_GEOGRAPHY.USURY_CAP_RATE_PCT`.
