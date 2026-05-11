# Auto Finance Analytics - Payments Data Dictionary

Generated from `data_model/04_fact_payments.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `FACT_PAYMENT` | One row per payment posting event | 29 | `PAYMENT_SK` | 5 |
| `FACT_PAYMENT_REVERSAL` | One row per payment reversal event | 17 | `PAYMENT_REVERSAL_SK` | 3 |
| `FACT_FEE_ASSESSMENT` | One row per fee assessment | 15 | `FEE_ASSESSMENT_SK` | 0 |
| `FACT_AUTOPAY_ENROLLMENT` | One row per autopay enrollment history record | 18 | `AUTOPAY_SK` | 0 |
| `FACT_PAYOFF_QUOTE` | One row per payoff quote | 16 | `PAYOFF_QUOTE_SK` | 0 |

---

## FACT_PAYMENT

One row per payment posting event

- **Domain:** Payments
- **Grain:** One row per payment posting event
- **Primary Key:** PAYMENT_SK
- **Foreign Keys:** 5
- **Source DDL:** `data_model/04_fact_payments.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PAYMENT_SK` | INT | No | PK |  | Identity |  |
| `PAYMENT_ID` | VARCHAR(30) | No | UQ |  |  | Source system transaction ID |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `PAYMENT_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: posting date |
| `EFFECTIVE_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: effective date (may differ) |
| `DUE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: due date this payment satisfies |
| `PAYMENT_METHOD_SK` | INT | No | FK | DIM_PAYMENT_METHOD.PAYMENT_METHOD_SK |  | FK -> DIM_PAYMENT_METHOD |
| `PAYMENT_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Scheduled, Unscheduled, Curtailment, Payoff, Insurance, Recovery |
| `PAYMENT_CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  | IVR, Online Portal, Mobile App, Mail, Dealer, Agent, Auto-ACH |
| `TOTAL_PAYMENT_AMT` | DECIMAL(10,2) | No |  |  |  | Total payment amount USD |
| `PRINCIPAL_APPLIED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `INTEREST_APPLIED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `FEES_APPLIED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `LATE_CHARGE_APPLIED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `SUSPENSE_AMT` | DECIMAL(10,2) | No |  |  | Default 0 | Held in suspense (partial payment) |
| `UNAPPLIED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `DAYS_PAST_DUE_AT_PAYMENT_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `PAYMENT_STATUS_CD` | VARCHAR(20) | No |  |  |  | Cleared, Returned, Reversed, Void, Pending |
| `CONFIRMATION_NBR` | VARCHAR(30) | Yes |  |  |  | Customer-facing confirmation number |
| `CHECK_NBR` | VARCHAR(20) | Yes |  |  |  | Check number for paper payments |
| `ROUTING_NBR` | CHAR(9) | Yes |  |  |  | Bank routing number (ACH) |
| `ACCOUNT_LAST4` | CHAR(4) | Yes |  |  |  | Last 4 of bank account (masked) |
| `PROCESSOR_REFERENCE_ID` | VARCHAR(50) | Yes |  |  |  | Payment processor transaction ID |
| `ENTERED_BY_EMPLOYEE_SK` | INT | Yes | FK | DIM_EMPLOYEE.EMPLOYEE_SK |  | FK -> DIM_EMPLOYEE; NULL if self-service |
| `PROMISE_TO_PAY_SK` | INT | Yes |  |  |  | FK -> FACT_PROMISE_TO_PAY (if payment fulfilled a PTP) |
| `CONVENIENCE_FEE_AMT` | DECIMAL(6,2) | No |  |  | Default 0 |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_PAYMENT_REVERSAL

Payment return / reversal events (NSF, stop pay, ACH return)

- **Domain:** Payments
- **Grain:** One row per payment reversal event
- **Primary Key:** PAYMENT_REVERSAL_SK
- **Foreign Keys:** 3
- **Source DDL:** `data_model/04_fact_payments.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PAYMENT_REVERSAL_SK` | INT | No | PK |  | Identity |  |
| `PAYMENT_SK` | INT | No | FK | FACT_PAYMENT.PAYMENT_SK |  | FK -> FACT_PAYMENT (original) |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `REVERSAL_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `REVERSAL_REASON_CD` | VARCHAR(20) | No |  |  |  | NSF, Stop Payment, ACH Return, Fraud, Error |
| `ACH_RETURN_CODE_CD` | VARCHAR(5) | Yes |  |  |  | NACHA return code (R01, R02, R09, etc.) |
| `ACH_RETURN_REASON_NM` | NVARCHAR(100) | Yes |  |  |  | NACHA return reason description |
| `REVERSED_AMOUNT_AMT` | DECIMAL(10,2) | No |  |  |  |  |
| `NSF_FEE_ASSESSED_AMT` | DECIMAL(6,2) | No |  |  | Default 0 |  |
| `NSF_FEE_WAIVED_AMT` | DECIMAL(6,2) | No |  |  | Default 0 |  |
| `REVERSAL_SEQUENCE_NBR` | SMALLINT | No |  |  | Default 1 | 1st, 2nd, 3rd NSF on account |
| `PRIOR_PRINCIPAL_BALANCE_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `POST_REVERSAL_PRINCIPAL_BALANCE_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `AUTOPAY_SUSPENDED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [AUTOPAY_SUSPENDED_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_FEE_ASSESSMENT

Fee levy and waiver tracking

- **Domain:** Payments
- **Grain:** One row per fee assessment
- **Primary Key:** FEE_ASSESSMENT_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/04_fact_payments.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `FEE_ASSESSMENT_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `ASSESSMENT_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `FEE_TYPE_CD` | VARCHAR(30) | No |  |  |  | Late Charge, NSF Fee, Repo Fee, CPI Premium, Ancillary |
| `FEE_AMOUNT_AMT` | DECIMAL(8,2) | No |  |  |  |  |
| `FEE_WAIVED_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `FEE_PAID_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `FEE_OUTSTANDING_AMT` | Computed | Computed |  |  | AS ([FEE_AMOUNT_AMT] - [FEE_WAIVED_AMT] - [FEE_PAID_AMT]) PERSISTED | Computed column |
| `WAIVER_REASON_CD` | VARCHAR(30) | Yes |  |  |  | Goodwill, Policy, First Offense, Hardship |
| `WAIVED_BY_EMPLOYEE_SK` | INT | Yes |  |  |  | FK -> DIM_EMPLOYEE |
| `PAYMENT_SK` | INT | Yes |  |  |  | FK -> FACT_PAYMENT that satisfied fee |
| `LATE_CHARGE_GRACE_DAYS_NBR` | SMALLINT | Yes |  |  |  | Grace period before this late charge assessed |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_AUTOPAY_ENROLLMENT

ACH / autopay enrollment history

- **Domain:** Payments
- **Grain:** One row per autopay enrollment history record
- **Primary Key:** AUTOPAY_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/04_fact_payments.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `AUTOPAY_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `ENROLLMENT_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `CANCELLATION_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE; NULL if still active |
| `PAYMENT_METHOD_SK` | INT | No |  |  |  | FK -> DIM_PAYMENT_METHOD |
| `BANK_ROUTING_NBR` | CHAR(9) | Yes |  |  |  | Masked routing number |
| `BANK_ACCOUNT_LAST4` | CHAR(4) | Yes |  |  |  | Last 4 digits of bank account |
| `BANK_ACCOUNT_TYPE_CD` | VARCHAR(10) | Yes |  |  |  | Checking, Savings |
| `PAYMENT_DAY_NBR` | SMALLINT | Yes |  |  |  | Day of month for autopay debit (1-28) |
| `PAYMENT_AMOUNT_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Scheduled Amount, Full Balance, Minimum Due |
| `CUSTOM_AMOUNT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Custom dollar amount if specified |
| `ENROLLMENT_CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  | Online, Phone, Paper, Agent |
| `CANCELLATION_REASON_CD` | VARCHAR(30) | Yes |  |  |  | NSF History, Customer Request, Account Closed |
| `CONSECUTIVE_NSF_CNT` | SMALLINT | No |  |  | Default 0 |  |
| `STATUS_CD` | VARCHAR(15) | No |  |  |  | Active, Suspended, Cancelled |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_PAYOFF_QUOTE

Payoff quote history for payoff requests

- **Domain:** Payments
- **Grain:** One row per payoff quote
- **Primary Key:** PAYOFF_QUOTE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/04_fact_payments.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PAYOFF_QUOTE_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `QUOTE_GENERATED_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `GOOD_THROUGH_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE: quote expiration |
| `PAYOFF_AMOUNT_AMT` | DECIMAL(12,2) | No |  |  |  | Total payoff amount USD |
| `PRINCIPAL_BALANCE_AMT` | DECIMAL(12,2) | No |  |  |  |  |
| `ACCRUED_INTEREST_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `FEES_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `PER_DIEM_AMT` | DECIMAL(8,4) | No |  |  |  | Daily interest accrual USD |
| `QUOTE_CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  | Phone, Online, IVR, Dealer, Payoff Dept |
| `REQUESTED_BY_CD` | VARCHAR(20) | Yes |  |  |  | Customer, Dealer, Insurer, Attorney |
| `FULFILLED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [FULFILLED_IND] IN ('Y','N') |  |
| `FULFILLED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
