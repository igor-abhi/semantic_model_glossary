# Auto Finance Analytics - Insurance Data Dictionary

Generated from `data_model/09_fact_insurance.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `DIM_INSURANCE_TYPE` | Insurance product type reference | 11 | `INSURANCE_TYPE_SK` | 0 |
| `FACT_INSURANCE_POLICY` | One row per insurance policy associated with a loan | 28 | `INSURANCE_POLICY_SK` | 5 |
| `FACT_INSURANCE_CLAIM` | One row per insurance claim event | 28 | `INSURANCE_CLAIM_SK` | 0 |
| `FACT_CPI_MONITORING` | One row per CPI monitoring event | 18 | `CPI_MONITORING_SK` | 0 |

---

## DIM_INSURANCE_TYPE

Insurance product type reference

- **Domain:** Insurance
- **Grain:** Insurance product type reference
- **Primary Key:** INSURANCE_TYPE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/09_fact_insurance.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `INSURANCE_TYPE_SK` | INT | No | PK |  | Identity |  |
| `INSURANCE_TYPE_CD` | VARCHAR(20) | No | UQ |  |  | GAP, CPI, Credit Life, Credit Disability, Physical Damage |
| `INSURANCE_TYPE_NM` | NVARCHAR(50) | No |  |  |  |  |
| `INSURANCE_CATEGORY_CD` | VARCHAR(20) | Yes |  |  |  | Collateral, Credit, Ancillary |
| `PROVIDER_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `COVERAGE_DESC` | NVARCHAR(1000) | Yes |  |  |  |  |
| `FINANCED_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [FINANCED_IND] IN ('Y','N') |  |
| `REQUIRED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [REQUIRED_IND] IN ('Y','N') |  |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## FACT_INSURANCE_POLICY

One row per insurance policy associated with a loan

- **Domain:** Insurance
- **Grain:** One row per insurance policy associated with a loan
- **Primary Key:** INSURANCE_POLICY_SK
- **Foreign Keys:** 5
- **Source DDL:** `data_model/09_fact_insurance.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `INSURANCE_POLICY_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `INSURANCE_TYPE_SK` | INT | No | FK | DIM_INSURANCE_TYPE.INSURANCE_TYPE_SK |  | FK -> DIM_INSURANCE_TYPE |
| `POLICY_NBR` | VARCHAR(30) | Yes |  |  |  | Insurer's policy number |
| `PROVIDER_NM` | NVARCHAR(100) | Yes |  |  |  | Insurance carrier name |
| `POLICY_STATUS_CD` | VARCHAR(20) | No |  |  |  | Active, Cancelled, Expired, Claimed |
| `EFFECTIVE_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `EXPIRATION_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `CANCELLATION_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE; NULL if active |
| `CANCELLATION_REASON_CD` | VARCHAR(30) | Yes |  |  |  | Loan Payoff, Customer Request, GAP Claim Paid |
| `PREMIUM_AMOUNT_AMT` | DECIMAL(8,2) | Yes |  |  |  |  |
| `PREMIUM_FINANCED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [PREMIUM_FINANCED_IND] IN ('Y','N') |  |
| `PREMIUM_FINANCED_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `PREMIUM_PAID_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `REFUND_AMT` | DECIMAL(8,2) | No |  |  | Default 0 | Pro-rated refund on cancellation |
| `COVERAGE_AMOUNT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Maximum benefit limit USD |
| `DEDUCTIBLE_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `VEHICLE_SK` | INT | Yes | FK | DIM_VEHICLE.VEHICLE_SK |  | FK -> DIM_VEHICLE (collateral covered) |
| `BORROWER_CUST_SK` | INT | Yes | FK | DIM_CUSTOMER.CUSTOMER_SK |  | FK -> DIM_CUSTOMER (insured party) |
| `CPI_FORCED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [CPI_FORCED_IND] IN ('Y','N') |  |
| `CPI_FORCE_PLACED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `CPI_VOLUNTARY_IND` | CHAR(1) | No |  |  | Default 'N'; Check [CPI_VOLUNTARY_IND] IN ('Y','N') |  |
| `EVIDENCE_OF_INSURANCE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: EOI received |
| `DEALER_SK` | INT | Yes | FK | DIM_DEALER.DEALER_SK |  | FK -> DIM_DEALER (where product was sold) |
| `F_AND_I_PRODUCT_IND` | CHAR(1) | No |  |  | Default 'N'; Check [F_AND_I_PRODUCT_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_INSURANCE_CLAIM

Insurance claim events against a policy

- **Domain:** Insurance
- **Grain:** One row per insurance claim event
- **Primary Key:** INSURANCE_CLAIM_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/09_fact_insurance.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `INSURANCE_CLAIM_SK` | INT | No | PK |  | Identity |  |
| `INSURANCE_POLICY_SK` | INT | No |  |  |  | FK -> FACT_INSURANCE_POLICY |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `CLAIM_NBR` | VARCHAR(30) | Yes |  |  |  |  |
| `LOSS_EVENT_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: accident/loss date |
| `CLAIM_FILED_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `CLAIM_APPROVED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `CLAIM_PAID_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `CLAIM_STATUS_CD` | VARCHAR(20) | No |  |  |  | Filed, Under Review, Approved, Paid, Denied, Withdrawn |
| `CLAIM_TYPE_CD` | VARCHAR(30) | Yes |  |  |  | Total Loss, GAP, Death, Disability, Involuntary Unemployment |
| `TOTAL_LOSS_IND` | CHAR(1) | No |  |  | Default 'N'; Check [TOTAL_LOSS_IND] IN ('Y','N') |  |
| `LOSS_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Collision, Comprehensive, Theft, Flood, Fire |
| `PRIMARY_INSURANCE_SETTLEMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Primary carrier (borrower's own insurance) payment |
| `GAP_CLAIM_AMOUNT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Amount submitted to GAP carrier |
| `GAP_APPROVED_AMOUNT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Approved GAP benefit |
| `LOAN_BALANCE_AT_LOSS_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `VEHICLE_ACV_AMT` | DECIMAL(10,2) | Yes |  |  |  | Actual Cash Value at time of loss |
| `DEFICIENCY_COVERED_AMT` | DECIMAL(10,2) | Yes |  |  |  | Deficiency covered by GAP |
| `DENIAL_REASON_CD` | VARCHAR(30) | Yes |  |  |  |  |
| `CLAIM_PAYMENT_SK` | INT | Yes |  |  |  | FK -> FACT_PAYMENT (proceeds applied to loan) |
| `CPI_LOSS_AMOUNT_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `CREDIT_LIFE_BENEFIT_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `CREDIT_DISABILITY_BENEFIT_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `DISABILITY_START_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `DISABILITY_END_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_CPI_MONITORING

CPI compliance tracking - borrower insurance verification

- **Domain:** Insurance
- **Grain:** One row per CPI monitoring event
- **Primary Key:** CPI_MONITORING_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/09_fact_insurance.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `CPI_MONITORING_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `MONITORING_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `INSURANCE_STATUS_CD` | VARCHAR(20) | No |  |  |  | Insured, Lapsed, Unknown, Force-Placed |
| `BORROWER_CARRIER_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `BORROWER_POLICY_NBR` | VARCHAR(30) | Yes |  |  |  |  |
| `BORROWER_COVERAGE_START_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `BORROWER_COVERAGE_END_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `LAPSE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: when coverage lapsed |
| `NOTICE_1_SENT_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: 1st lapse notice |
| `NOTICE_2_SENT_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: 2nd lapse notice |
| `FORCE_PLACE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: when CPI was force-placed |
| `CPI_PREMIUM_CHARGED_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `DAYS_UNINSURED_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `MONITORING_SOURCE_CD` | VARCHAR(20) | Yes |  |  |  | Lender Exchange, IMS, CLUE, Manual |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
