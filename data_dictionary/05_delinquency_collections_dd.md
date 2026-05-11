# Auto Finance Analytics - Delinquency And Collections Data Dictionary

Generated from `data_model/05_fact_delinquency_collections.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `DIM_COLLECTION_QUEUE` | Collection queue definitions (placed here with its domain) | 11 | `COLLECTION_QUEUE_SK` | 0 |
| `FACT_DELINQUENCY` | One row per loan per delinquency snapshot date | 25 | `DELINQUENCY_SK` | 5 |
| `FACT_COLLECTION_ACTIVITY` | One row per collection contact or action | 22 | `COLLECTION_ACTIVITY_SK` | 4 |
| `FACT_PROMISE_TO_PAY` | One row per promise-to-pay arrangement | 23 | `PROMISE_TO_PAY_SK` | 0 |
| `FACT_LOSS_MITIGATION` | One row per loss mitigation arrangement | 25 | `LOSS_MITIGATION_SK` | 0 |
| `FACT_SKIP_TRACE` | One row per skip trace action | 15 | `SKIP_TRACE_SK` | 0 |

---

## DIM_COLLECTION_QUEUE

Collection queue definitions (placed here with its domain)

- **Domain:** Delinquency And Collections
- **Grain:** Collection queue definitions (placed here with its domain)
- **Primary Key:** COLLECTION_QUEUE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/05_fact_delinquency_collections.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `COLLECTION_QUEUE_SK` | INT | No | PK |  | Identity |  |
| `QUEUE_CD` | VARCHAR(20) | No | UQ |  |  |  |
| `QUEUE_NM` | NVARCHAR(50) | No |  |  |  |  |
| `QUEUE_CATEGORY_CD` | VARCHAR(30) | Yes |  |  |  | Early Stage, Late Stage, Recovery, Skip, BK, Legal, Military |
| `DPD_RANGE_FROM_NBR` | SMALLINT | Yes |  |  |  |  |
| `DPD_RANGE_TO_NBR` | SMALLINT | Yes |  |  |  |  |
| `QUEUE_PRIORITY_NBR` | SMALLINT | Yes |  |  |  |  |
| `DIALER_QUEUE_IND` | CHAR(1) | No |  |  | Default 'N'; Check [DIALER_QUEUE_IND] IN ('Y','N') |  |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## FACT_DELINQUENCY

Monthly (or daily) delinquency snapshot per loan Use month-end snapshots for portfolio delinquency reporting

- **Domain:** Delinquency And Collections
- **Grain:** One row per loan per delinquency snapshot date
- **Primary Key:** DELINQUENCY_SK
- **Foreign Keys:** 5
- **Source DDL:** `data_model/05_fact_delinquency_collections.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `DELINQUENCY_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK, UQ | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `SNAPSHOT_DT_SK` | INT | No | FK, UQ | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `LOAN_STATUS_SK` | INT | No | FK | DIM_LOAN_STATUS.LOAN_STATUS_SK |  | FK -> DIM_LOAN_STATUS |
| `DAYS_PAST_DUE_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `DPD_BUCKET_CD` | VARCHAR(10) | No |  |  |  | Current, 1-29, 30-59, 60-89, 90-119, 120+, CO |
| `CONTRACTUAL_BUCKET_CD` | VARCHAR(10) | Yes |  |  |  | 0, 1, 2, 3, 4+ (missed payments) |
| `PAYMENTS_PAST_DUE_CNT` | SMALLINT | No |  |  | Default 0 |  |
| `PAST_DUE_AMOUNT_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `PRINCIPAL_BALANCE_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `TOTAL_BALANCE_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `COLLECTION_QUEUE_SK` | INT | Yes | FK | DIM_COLLECTION_QUEUE.COLLECTION_QUEUE_SK |  | FK -> DIM_COLLECTION_QUEUE |
| `ASSIGNED_COLLECTOR_SK` | INT | Yes | FK | DIM_EMPLOYEE.EMPLOYEE_SK |  | FK -> DIM_EMPLOYEE |
| `ACTIVE_PTP_IND` | CHAR(1) | No |  |  | Default 'N'; Check [ACTIVE_PTP_IND] IN ('Y','N') |  |
| `ACTIVE_MODIFICATION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [ACTIVE_MODIFICATION_IND] IN ('Y','N') |  |
| `BANKRUPTCY_IND` | CHAR(1) | No |  |  | Default 'N'; Check [BANKRUPTCY_IND] IN ('Y','N') |  |
| `REPOSSESSION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [REPOSSESSION_IND] IN ('Y','N') |  |
| `SKIP_IND` | CHAR(1) | No |  |  | Default 'N'; Check [SKIP_IND] IN ('Y','N') |  |
| `MILITARY_SCRA_IND` | CHAR(1) | No |  |  | Default 'N'; Check [MILITARY_SCRA_IND] IN ('Y','N') |  |
| `NATURAL_DISASTER_IND` | CHAR(1) | No |  |  | Default 'N'; Check [NATURAL_DISASTER_IND] IN ('Y','N') |  |
| `MONTHS_ON_BOOK_NBR` | SMALLINT | Yes |  |  |  |  |
| `VINTAGE_MONTH_YYYYMM` | INT | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_COLLECTION_ACTIVITY

One row per collection contact or action

- **Domain:** Delinquency And Collections
- **Grain:** One row per collection contact or action
- **Primary Key:** COLLECTION_ACTIVITY_SK
- **Foreign Keys:** 4
- **Source DDL:** `data_model/05_fact_delinquency_collections.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `COLLECTION_ACTIVITY_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `ACTIVITY_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `ACTIVITY_TIME_TM` | TIME(0) | Yes |  |  |  | Time of contact (for FDCPA compliance) |
| `COLLECTOR_EMPLOYEE_SK` | INT | Yes | FK | DIM_EMPLOYEE.EMPLOYEE_SK |  | FK -> DIM_EMPLOYEE |
| `COLLECTION_QUEUE_SK` | INT | Yes | FK | DIM_COLLECTION_QUEUE.COLLECTION_QUEUE_SK |  | FK -> DIM_COLLECTION_QUEUE |
| `ACTIVITY_TYPE_CD` | VARCHAR(20) | No |  |  |  | Call Outbound, Call Inbound, SMS, Email, Letter, Field Visit, Skip Trace |
| `CONTACT_RESULT_CD` | VARCHAR(20) | Yes |  |  |  | Right Party Contact, Wrong Party, No Answer, Voicemail, Busy, Disconnected |
| `DISPOSITION_CD` | VARCHAR(30) | Yes |  |  |  | PTP, Refused, Hardship, BK Notice, Dispute, Fraud, Account Review |
| `CONTACT_PARTY_CD` | VARCHAR(20) | Yes |  |  |  | Borrower, Co-Borrower, Reference, Employer, Attorney |
| `CALL_DURATION_SECONDS_NBR` | INT | Yes |  |  |  |  |
| `NOTES_TXT` | NVARCHAR(2000) | Yes |  |  |  |  |
| `DAYS_PAST_DUE_NBR` | SMALLINT | Yes |  |  |  |  |
| `PAST_DUE_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `PROMISE_TO_PAY_SK` | INT | Yes |  |  |  | FK -> FACT_PROMISE_TO_PAY (if PTP created) |
| `DIALER_CAMPAIGN_CD` | VARCHAR(30) | Yes |  |  |  |  |
| `CALL_SESSION_ID` | VARCHAR(50) | Yes |  |  |  |  |
| `LETTER_TEMPLATE_CD` | VARCHAR(30) | Yes |  |  |  |  |
| `EMAIL_TEMPLATE_CD` | VARCHAR(30) | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_PROMISE_TO_PAY

One row per PTP arrangement

- **Domain:** Delinquency And Collections
- **Grain:** One row per promise-to-pay arrangement
- **Primary Key:** PROMISE_TO_PAY_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/05_fact_delinquency_collections.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PROMISE_TO_PAY_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `COLLECTION_ACTIVITY_SK` | INT | Yes |  |  |  | FK -> FACT_COLLECTION_ACTIVITY |
| `COLLECTOR_EMPLOYEE_SK` | INT | Yes |  |  |  | FK -> DIM_EMPLOYEE |
| `PTP_CREATED_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `PROMISE_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE: date customer promised to pay |
| `PROMISE_AMOUNT_AMT` | DECIMAL(10,2) | No |  |  |  | Total promise amount USD |
| `PTP_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Full Cure, Partial, Multi-Part |
| `INSTALLMENT_1_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `INSTALLMENT_1_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `INSTALLMENT_2_DT_SK` | INT | Yes |  |  |  |  |
| `INSTALLMENT_2_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `INSTALLMENT_3_DT_SK` | INT | Yes |  |  |  |  |
| `INSTALLMENT_3_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `PTP_STATUS_CD` | VARCHAR(20) | No |  |  |  | Pending, Kept, Broken, Partial, Expired |
| `PTP_OUTCOME_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: date outcome determined |
| `AMOUNT_RECEIVED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `PAYMENT_SK` | INT | Yes |  |  |  | FK -> FACT_PAYMENT |
| `BROKEN_REASON_CD` | VARCHAR(30) | Yes |  |  |  |  |
| `PTP_SEQUENCE_NBR` | SMALLINT | No |  |  | Default 1 | How many PTPs on this account |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_LOSS_MITIGATION

Deferments, extensions, modifications, forbearance

- **Domain:** Delinquency And Collections
- **Grain:** One row per loss mitigation arrangement
- **Primary Key:** LOSS_MITIGATION_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/05_fact_delinquency_collections.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `LOSS_MITIGATION_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `ARRANGEMENT_TYPE_CD` | VARCHAR(20) | No |  |  |  | Deferral, Extension, Rate Reduction, Term Extension, Forbearance, Modification |
| `REQUEST_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `APPROVED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `EFFECTIVE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `EXPIRATION_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `APPROVED_BY_EMPLOYEE_SK` | INT | Yes |  |  |  | FK -> DIM_EMPLOYEE |
| `MONTHS_DEFERRED_NBR` | SMALLINT | Yes |  |  |  |  |
| `ORIGINAL_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `NEW_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `ORIGINAL_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `NEW_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `ORIGINAL_MATURITY_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `NEW_MATURITY_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `HARDSHIP_REASON_CD` | VARCHAR(30) | Yes |  |  |  | Job Loss, Medical, Divorce, Military, Natural Disaster |
| `ARRANGEMENT_STATUS_CD` | VARCHAR(20) | No |  |  |  | Active, Completed, Defaulted, Cancelled |
| `ARRANGEMENT_SEQUENCE_NBR` | SMALLINT | No |  |  | Default 1 |  |
| `PRINCIPAL_FORGIVEN_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `INTEREST_FORGIVEN_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `FEES_FORGIVEN_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `COSIGNED_BY_CUSTOMER_IND` | CHAR(1) | No |  |  | Default 'N'; Check [COSIGNED_BY_CUSTOMER_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_SKIP_TRACE

Skip tracing activity to locate unreachable borrowers

- **Domain:** Delinquency And Collections
- **Grain:** One row per skip trace action
- **Primary Key:** SKIP_TRACE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/05_fact_delinquency_collections.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `SKIP_TRACE_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `CUSTOMER_SK` | INT | No |  |  |  | FK -> DIM_CUSTOMER |
| `TRACE_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `TRACE_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Internal, LexisNexis, TransUnion TLO, Investigator |
| `TRACE_RESULT_CD` | VARCHAR(20) | Yes |  |  |  | Located, Not Found, Deceased, Incarcerated |
| `NEW_ADDRESS_FOUND_IND` | CHAR(1) | No |  |  | Default 'N'; Check [NEW_ADDRESS_FOUND_IND] IN ('Y','N') |  |
| `NEW_PHONE_FOUND_IND` | CHAR(1) | No |  |  | Default 'N'; Check [NEW_PHONE_FOUND_IND] IN ('Y','N') |  |
| `NEW_EMPLOYER_FOUND_IND` | CHAR(1) | No |  |  | Default 'N'; Check [NEW_EMPLOYER_FOUND_IND] IN ('Y','N') |  |
| `COST_AMT` | DECIMAL(6,2) | Yes |  |  |  |  |
| `ASSIGNED_COLLECTOR_SK` | INT | Yes |  |  |  | FK -> DIM_EMPLOYEE |
| `DAYS_SKIPPED_NBR` | INT | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
