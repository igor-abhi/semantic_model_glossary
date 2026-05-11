# Auto Finance Analytics - Credit Bureau Data Dictionary

Generated from `data_model/10_fact_credit_bureau.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `DIM_CREDIT_BUREAU` | Credit bureau reference (EFX, EXP, TU) | 10 | `CREDIT_BUREAU_SK` | 0 |
| `FACT_CREDIT_BUREAU_RPT` | One row per loan per bureau per reporting cycle | 29 | `CREDIT_BUREAU_RPT_SK` | 4 |
| `FACT_CREDIT_SCORE_HISTORY` | One row per customer score pull | 19 | `CREDIT_SCORE_HISTORY_SK` | 0 |
| `FACT_DISPUTE_MANAGEMENT` | One row per consumer dispute | 19 | `DISPUTE_SK` | 0 |

---

## DIM_CREDIT_BUREAU

Credit bureau reference (EFX, EXP, TU)

- **Domain:** Credit Bureau
- **Grain:** Credit bureau reference (EFX, EXP, TU)
- **Primary Key:** CREDIT_BUREAU_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/10_fact_credit_bureau.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `CREDIT_BUREAU_SK` | INT | No | PK |  | Identity |  |
| `BUREAU_CD` | VARCHAR(20) | No | UQ |  |  | EFX, EXP, TU |
| `BUREAU_NM` | VARCHAR(30) | No |  |  |  |  |
| `BUREAU_SHORT_NM` | VARCHAR(15) | No |  |  |  | Equifax, Experian, TransUnion |
| `FURNISHER_ID` | VARCHAR(20) | Yes |  |  |  | Lender's furnisher ID at this bureau |
| `METRO_2_FORMAT_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [METRO_2_FORMAT_IND] IN ('Y','N') |  |
| `REPORTING_FREQUENCY_CD` | VARCHAR(15) | Yes |  |  |  | Monthly, Semi-Monthly |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## FACT_CREDIT_BUREAU_RPT

Monthly tradeline reporting - one row per loan per bureau per cycle Metro 2 format data; used for compliance audit and error detection

- **Domain:** Credit Bureau
- **Grain:** One row per loan per bureau per reporting cycle
- **Primary Key:** CREDIT_BUREAU_RPT_SK
- **Foreign Keys:** 4
- **Source DDL:** `data_model/10_fact_credit_bureau.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `CREDIT_BUREAU_RPT_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK, UQ | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `CREDIT_BUREAU_SK` | INT | No | FK, UQ | DIM_CREDIT_BUREAU.CREDIT_BUREAU_SK |  | FK -> DIM_CREDIT_BUREAU |
| `REPORT_CYCLE_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: reporting cycle date |
| `REPORT_CYCLE_YYYYMM` | INT | No | UQ |  |  | Reporting month YYYYMM |
| `CUSTOMER_SK` | INT | No | FK | DIM_CUSTOMER.CUSTOMER_SK |  | FK -> DIM_CUSTOMER |
| `ACCOUNT_TYPE_CD` | CHAR(2) | Yes |  |  |  | Metro 2 Fields Metro 2 account type (01=Auto loan) |
| `ACCOUNT_STATUS_CD` | VARCHAR(5) | Yes |  |  |  | Metro 2 account status code |
| `PAYMENT_RATING_CD` | VARCHAR(5) | Yes |  |  |  | Metro 2 payment rating (0,1,2,3,etc.) |
| `PAYMENT_HISTORY_PROFILE` | CHAR(24) | Yes |  |  |  | 24-month payment history string |
| `SPECIAL_COMMENT_CD` | VARCHAR(5) | Yes |  |  |  | Metro 2 special comment code |
| `COMPLIANCE_CONDITION_CD` | VARCHAR(5) | Yes |  |  |  | Metro 2 compliance condition |
| `CURRENT_BALANCE_AMT` | DECIMAL(12,2) | No |  |  | Default 0 | Reported balances |
| `AMOUNT_PAST_DUE_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `SCHEDULED_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `ACTUAL_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `ORIGINAL_CHARGE_OFF_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `DATE_OF_FIRST_DELINQUENCY_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: DOFD (critical for scoring) |
| `DAYS_PAST_DUE_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `OPEN_CLOSED_IND` | CHAR(1) | Yes |  |  | Check [OPEN_CLOSED_IND] IN ('O','C') |  |
| `CONSUMER_INFO_INDICATOR_CD` | VARCHAR(5) | Yes |  |  |  |  |
| `ECOA_CD` | CHAR(1) | Yes |  |  |  | ECOA designator for this tradeline |
| `FURNISHER_REFERENCE_NBR` | VARCHAR(30) | Yes |  |  |  |  |
| `REPORT_STATUS_CD` | VARCHAR(15) | No |  |  |  | Submission tracking Submitted, Accepted, Rejected, Resubmitted |
| `REJECTION_REASON_CD` | VARCHAR(30) | Yes |  |  |  |  |
| `FILE_SUBMISSION_ID` | VARCHAR(50) | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_CREDIT_SCORE_HISTORY

Customer credit score tracking over loan lifecycle

- **Domain:** Credit Bureau
- **Grain:** One row per customer score pull
- **Primary Key:** CREDIT_SCORE_HISTORY_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/10_fact_credit_bureau.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `CREDIT_SCORE_HISTORY_SK` | INT | No | PK |  | Identity |  |
| `CUSTOMER_SK` | INT | No |  |  |  | FK -> DIM_CUSTOMER |
| `LOAN_ACCOUNT_SK` | INT | Yes |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `SCORE_PULL_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `CREDIT_BUREAU_SK` | INT | No |  |  |  | FK -> DIM_CREDIT_BUREAU |
| `FICO_SCORE_NBR` | SMALLINT | Yes |  |  |  |  |
| `FICO_MODEL_VERSION_CD` | VARCHAR(20) | Yes |  |  |  | FICO 8, FICO Auto 8, FICO 9, VantageScore 4.0 |
| `VANTAGE_SCORE_NBR` | SMALLINT | Yes |  |  |  |  |
| `SCORE_REASON_1_CD` | VARCHAR(10) | Yes |  |  |  |  |
| `SCORE_REASON_2_CD` | VARCHAR(10) | Yes |  |  |  |  |
| `SCORE_REASON_3_CD` | VARCHAR(10) | Yes |  |  |  |  |
| `SCORE_REASON_4_CD` | VARCHAR(10) | Yes |  |  |  |  |
| `SCORE_PULL_REASON_CD` | VARCHAR(30) | Yes |  |  |  | Origination, Annual Review, Collections Trigger, Portfolio Monitor |
| `SCORE_CHANGE_NBR` | SMALLINT | Yes |  |  |  | Point change from prior pull |
| `CREDIT_TIER_SK` | INT | Yes |  |  |  | FK -> DIM_CREDIT_TIER |
| `MONTHS_ON_BOOK_AT_PULL_NBR` | SMALLINT | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_DISPUTE_MANAGEMENT

FCRA consumer dispute tracking 30-day resolution SLA required by law

- **Domain:** Credit Bureau
- **Grain:** One row per consumer dispute
- **Primary Key:** DISPUTE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/10_fact_credit_bureau.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `DISPUTE_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `CUSTOMER_SK` | INT | No |  |  |  | FK -> DIM_CUSTOMER |
| `CREDIT_BUREAU_SK` | INT | No |  |  |  | FK -> DIM_CREDIT_BUREAU |
| `DISPUTE_RECEIVED_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `DISPUTE_DUE_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE: FCRA 30/45 day deadline |
| `DISPUTE_RESOLVED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE; NULL if open |
| `DISPUTE_TYPE_CD` | VARCHAR(30) | Yes |  |  |  | Balance Error, Status Error, Not Mine, Payment History, Personal Info |
| `DISPUTE_CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  | Direct, ACDV, E-Oscar, Mail, Phone |
| `DISPUTE_REASON_TXT` | NVARCHAR(1000) | Yes |  |  |  |  |
| `INVESTIGATION_RESULT_CD` | VARCHAR(20) | Yes |  |  |  | Verified (no change), Updated, Deleted, Unresolvable |
| `CORRECTION_MADE_IND` | CHAR(1) | No |  |  | Default 'N'; Check [CORRECTION_MADE_IND] IN ('Y','N') |  |
| `CORRECTION_DESC` | NVARCHAR(500) | Yes |  |  |  |  |
| `METRO_2_UPDATE_SENT_IND` | CHAR(1) | No |  |  | Default 'N'; Check [METRO_2_UPDATE_SENT_IND] IN ('Y','N') |  |
| `DAYS_TO_RESOLVE_NBR` | SMALLINT | Yes |  |  |  | Computed: dispute resolved - received |
| `ESCALATED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [ESCALATED_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
