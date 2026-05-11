# Auto Finance Analytics - Bankruptcy Data Dictionary

Generated from `data_model/08_fact_bankruptcy.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `DIM_BANKRUPTCY_CHAPTER` | Chapter type reference (7, 11, 12, 13) | 10 | `BANKRUPTCY_CHAPTER_SK` | 0 |
| `FACT_BANKRUPTCY` | One row per bankruptcy filing associated with a loan | 39 | `BANKRUPTCY_SK` | 3 |
| `FACT_PROOF_OF_CLAIM` | One row per proof of claim per bankruptcy case | 23 | `PROOF_OF_CLAIM_SK` | 0 |
| `FACT_REAFFIRMATION` | One row per reaffirmation agreement | 17 | `REAFFIRMATION_SK` | 0 |
| `FACT_BK_TRUSTEE_PAYMENT` | One row per Chapter 13 trustee payment | 15 | `BK_TRUSTEE_PAYMENT_SK` | 0 |

---

## DIM_BANKRUPTCY_CHAPTER

Chapter type reference (7, 11, 12, 13)

- **Domain:** Bankruptcy
- **Grain:** Chapter type reference (7, 11, 12, 13)
- **Primary Key:** BANKRUPTCY_CHAPTER_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/08_fact_bankruptcy.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `BANKRUPTCY_CHAPTER_SK` | INT | No | PK |  | Identity |  |
| `CHAPTER_CD` | VARCHAR(5) | No | UQ |  |  | '7', '11', '12', '13' |
| `CHAPTER_NM` | NVARCHAR(50) | No |  |  |  |  |
| `CHAPTER_DESC` | NVARCHAR(1000) | Yes |  |  |  |  |
| `LIQUIDATION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [LIQUIDATION_IND] IN ('Y','N') |  |
| `REORGANIZATION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [REORGANIZATION_IND] IN ('Y','N') |  |
| `TYPICAL_DURATION_MONTHS_NBR` | SMALLINT | Yes |  |  |  |  |
| `AUTO_LOAN_TREATMENT_DESC` | NVARCHAR(1000) | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## FACT_BANKRUPTCY

One row per bankruptcy filing associated with a loan

- **Domain:** Bankruptcy
- **Grain:** One row per bankruptcy filing associated with a loan
- **Primary Key:** BANKRUPTCY_SK
- **Foreign Keys:** 3
- **Source DDL:** `data_model/08_fact_bankruptcy.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `BANKRUPTCY_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `CUSTOMER_SK` | INT | No | FK | DIM_CUSTOMER.CUSTOMER_SK |  | FK -> DIM_CUSTOMER (filing debtor) |
| `CASE_NBR` | VARCHAR(30) | No |  |  |  | Court-assigned case number |
| `CHAPTER_CD` | VARCHAR(5) | No |  |  |  | FK lookup via DIM_BANKRUPTCY_CHAPTER |
| `FILING_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `NOTIFICATION_RECEIVED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: when lender notified |
| `BANKRUPTCY_COURT_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `DISTRICT_CD` | VARCHAR(30) | Yes |  |  |  | Judicial district |
| `STATE_CD` | CHAR(2) | Yes |  |  |  |  |
| `TRUSTEE_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `DEBTOR_ATTORNEY_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `DEBTOR_ATTORNEY_FIRM_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `AUTOMATIC_STAY_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [AUTOMATIC_STAY_IND] IN ('Y','N') |  |
| `AUTOMATIC_STAY_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: stay effective date |
| `STAY_LIFTED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE; NULL if still in effect |
| `MOTION_FOR_RELIEF_FILED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `MOTION_FOR_RELIEF_GRANTED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `SURRENDER_VEHICLE_IND` | CHAR(1) | No |  |  | Default 'N'; Check [SURRENDER_VEHICLE_IND] IN ('Y','N') |  |
| `REAFFIRMATION_FILED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [REAFFIRMATION_FILED_IND] IN ('Y','N') |  |
| `CRAMDOWN_IND` | CHAR(1) | No |  |  | Default 'N'; Check [CRAMDOWN_IND] IN ('Y','N') |  |
| `CRAMDOWN_VALUE_AMT` | DECIMAL(12,2) | Yes |  |  |  | Court-approved collateral value (cramdown) |
| `PLAN_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Monthly plan payment through trustee |
| `PLAN_INTEREST_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Till rate for Ch13 plan |
| `PLAN_CONFIRMED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: Ch13 plan confirmation |
| `DISCHARGE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE; NULL if not discharged |
| `DISMISSAL_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE; NULL if not dismissed |
| `CONVERSION_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE (if chapter converted) |
| `CONVERTED_TO_CHAPTER_CD` | VARCHAR(5) | Yes |  |  |  |  |
| `OUTCOME_CD` | VARCHAR(20) | Yes |  |  |  | Active, Discharged, Dismissed, Converted, Reaffirmed |
| `CLAIM_SECURED_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `CLAIM_UNSECURED_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `BANKRUPTCY_ATTORNEY_NM` | NVARCHAR(100) | Yes |  |  |  | Lender's BK counsel |
| `ATTORNEY_FEES_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `MONTHS_IN_BANKRUPTCY_NBR` | SMALLINT | Yes |  |  |  |  |
| `PRIOR_BANKRUPTCY_CNT` | SMALLINT | No |  |  | Default 0 |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_PROOF_OF_CLAIM

POC filings - one row per POC per bankruptcy case

- **Domain:** Bankruptcy
- **Grain:** One row per proof of claim per bankruptcy case
- **Primary Key:** PROOF_OF_CLAIM_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/08_fact_bankruptcy.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PROOF_OF_CLAIM_SK` | INT | No | PK |  | Identity |  |
| `BANKRUPTCY_SK` | INT | No |  |  |  | FK -> FACT_BANKRUPTCY |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `CLAIM_FILED_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `CLAIMS_BAR_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: deadline to file |
| `CLAIM_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Secured, Unsecured, Priority, Mixed |
| `TOTAL_CLAIM_AMT` | DECIMAL(12,2) | No |  |  |  |  |
| `SECURED_CLAIM_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `UNSECURED_CLAIM_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `COLLATERAL_VALUE_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `PRE_PETITION_ARREARAGE_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `POST_PETITION_DEFAULT_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `INTEREST_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `CLAIM_OBJECTION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [CLAIM_OBJECTION_IND] IN ('Y','N') |  |
| `CLAIM_OBJECTION_RESOLVED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [CLAIM_OBJECTION_RESOLVED_IND] IN ('Y','N') |  |
| `CLAIM_ALLOWED_AMT` | DECIMAL(12,2) | Yes |  |  |  | Court-allowed amount |
| `AMENDED_POC_IND` | CHAR(1) | No |  |  | Default 'N'; Check [AMENDED_POC_IND] IN ('Y','N') |  |
| `AMENDED_REASON_TXT` | NVARCHAR(500) | Yes |  |  |  |  |
| `FILED_BY_ATTORNEY_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `PACER_DOCUMENT_ID` | VARCHAR(50) | Yes |  |  |  | PACER (federal court) document reference |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_REAFFIRMATION

Reaffirmation agreement tracking (Chapter 7)

- **Domain:** Bankruptcy
- **Grain:** One row per reaffirmation agreement
- **Primary Key:** REAFFIRMATION_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/08_fact_bankruptcy.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `REAFFIRMATION_SK` | INT | No | PK |  | Identity |  |
| `BANKRUPTCY_SK` | INT | No |  |  |  | FK -> FACT_BANKRUPTCY |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `AGREEMENT_SENT_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `AGREEMENT_SIGNED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `AGREEMENT_FILED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `COURT_APPROVED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `REAFFIRMED_BALANCE_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `REAFFIRMED_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `REAFFIRMED_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `STATUS_CD` | VARCHAR(20) | No |  |  |  | Sent, Signed, Filed, Approved, Rejected, Rescinded |
| `RESCISSION_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: borrower rescinded (60-day window) |
| `COURT_APPROVAL_REQUIRED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [COURT_APPROVAL_REQUIRED_IND] IN ('Y','N') |  |
| `DEBTOR_REPRESENTED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [DEBTOR_REPRESENTED_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_BK_TRUSTEE_PAYMENT

Chapter 13 trustee plan payment receipts

- **Domain:** Bankruptcy
- **Grain:** One row per Chapter 13 trustee payment
- **Primary Key:** BK_TRUSTEE_PAYMENT_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/08_fact_bankruptcy.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `BK_TRUSTEE_PAYMENT_SK` | INT | No | PK |  | Identity |  |
| `BANKRUPTCY_SK` | INT | No |  |  |  | FK -> FACT_BANKRUPTCY |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `PAYMENT_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `PAYMENT_PERIOD_YYYYMM` | INT | No |  |  |  | Plan period this payment covers |
| `TRUSTEE_PAYMENT_AMT` | DECIMAL(10,2) | No |  |  |  |  |
| `PRINCIPAL_APPLIED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `INTEREST_APPLIED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `ARREARAGE_APPLIED_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `PLAN_MONTH_NBR` | SMALLINT | Yes |  |  |  | Month number within the plan (1-60) |
| `TRUSTEE_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `CHECK_NBR` | VARCHAR(20) | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
