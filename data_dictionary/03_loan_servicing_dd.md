# Auto Finance Analytics - Loan Servicing Data Dictionary

Generated from `data_model/03_fact_loan_servicing.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `FACT_LOAN_ACCOUNT` | One row per funded loan; central account hub | 58 | `LOAN_ACCOUNT_SK` | 14 |
| `FACT_LOAN_BALANCE` | One row per loan per month-end snapshot | 28 | `LOAN_BALANCE_SK` | 3 |
| `FACT_ACCOUNT_STATUS_HISTORY` | One row per account status change | 16 | `STATUS_HISTORY_SK` | 5 |
| `FACT_RATE_CHANGE` | One row per interest-rate change | 14 | `RATE_CHANGE_SK` | 0 |
| `FACT_TITLE_LIEN` | One row per title/lien record | 16 | `TITLE_LIEN_SK` | 0 |

---

## FACT_LOAN_ACCOUNT

Central fact table - one row per funded loan Hub of the entire data model

- **Domain:** Loan Servicing
- **Grain:** One row per funded loan; central account hub
- **Primary Key:** LOAN_ACCOUNT_SK
- **Foreign Keys:** 14
- **Source DDL:** `data_model/03_fact_loan_servicing.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `LOAN_ACCOUNT_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_ID` | VARCHAR(30) | No | UQ |  |  | Source system account number |
| `APPLICATION_ID` | VARCHAR(30) | Yes |  |  |  | Originating application ID |
| `LOAN_APPLICATION_SK` | INT | Yes | FK | FACT_LOAN_APPLICATION.LOAN_APPLICATION_SK |  | FK -> FACT_LOAN_APPLICATION |
| `BORROWER_CUST_SK` | INT | No | FK | DIM_CUSTOMER.CUSTOMER_SK |  | FK -> DIM_CUSTOMER (primary) |
| `COBORROWER_CUST_SK` | INT | Yes | FK | DIM_CUSTOMER.CUSTOMER_SK |  | FK -> DIM_CUSTOMER (co-borrower) |
| `VEHICLE_SK` | INT | No | FK | DIM_VEHICLE.VEHICLE_SK |  | FK -> DIM_VEHICLE |
| `DEALER_SK` | INT | No | FK | DIM_DEALER.DEALER_SK |  | FK -> DIM_DEALER |
| `PRODUCT_SK` | INT | No | FK | DIM_PRODUCT.PRODUCT_SK |  | FK -> DIM_PRODUCT |
| `CREDIT_TIER_SK` | INT | No | FK | DIM_CREDIT_TIER.CREDIT_TIER_SK |  | FK -> DIM_CREDIT_TIER (at booking) |
| `CURRENT_LOAN_STATUS_SK` | INT | No | FK | DIM_LOAN_STATUS.LOAN_STATUS_SK |  | FK -> DIM_LOAN_STATUS |
| `STATE_CD` | CHAR(2) | Yes |  |  |  | Borrower state at origination |
| `CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  | Origination channel |
| `FUNDING_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | Key dates FK -> DIM_DATE: booking date |
| `FIRST_PMT_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: first payment due |
| `MATURITY_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: original maturity |
| `CURRENT_MATURITY_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: current maturity (may extend with deferrals) |
| `NEXT_PMT_DUE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: next payment due |
| `LAST_PMT_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: last payment received |
| `PAYOFF_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: paid-in-full date |
| `CHARGE_OFF_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: charge-off date |
| `ORIGINAL_LOAN_AMOUNT_AMT` | DECIMAL(12,2) | No |  |  |  | Origination amounts Original principal USD |
| `FUNDING_AMOUNT_AMT` | DECIMAL(12,2) | Yes |  |  |  | Amount funded to dealer USD |
| `ORIGINAL_INTEREST_RATE_PCT` | DECIMAL(7,4) | No |  |  |  | Contract interest rate (%) |
| `APR_PCT` | DECIMAL(7,4) | Yes |  |  |  | Annual Percentage Rate Reg Z (%) |
| `ORIGINAL_TERM_MONTHS_NBR` | SMALLINT | No |  |  |  | Original term in months |
| `ORIGINAL_PAYMENT_AMT` | DECIMAL(10,2) | No |  |  |  | Original scheduled monthly payment USD |
| `CURRENT_INTEREST_RATE_PCT` | DECIMAL(7,4) | No |  |  |  | Current state Current effective rate (may differ if modified) |
| `CURRENT_PAYMENT_AMT` | DECIMAL(10,2) | No |  |  |  | Current scheduled payment USD |
| `CURRENT_PRINCIPAL_BALANCE_AMT` | DECIMAL(12,2) | No |  |  | Default 0 | Current principal balance USD |
| `CURRENT_INTEREST_BALANCE_AMT` | DECIMAL(10,2) | No |  |  | Default 0 | Accrued unpaid interest USD |
| `CURRENT_FEES_BALANCE_AMT` | DECIMAL(10,2) | No |  |  | Default 0 | Outstanding fees USD |
| `CURRENT_TOTAL_BALANCE_AMT` | DECIMAL(12,2) | No |  |  | Default 0 | Total amount owed USD |
| `REMAINING_TERM_MONTHS_NBR` | SMALLINT | Yes |  |  |  |  |
| `DAYS_PAST_DUE_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `LAST_PMT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Amount of most recent payment USD |
| `ORIGINAL_VEHICLE_VALUE_AMT` | DECIMAL(10,2) | Yes |  |  |  | Vehicle / collateral Vehicle value at origination USD |
| `CURRENT_VEHICLE_VALUE_AMT` | DECIMAL(10,2) | Yes |  |  |  | Estimated current value USD |
| `ORIGINAL_LTV_PCT` | DECIMAL(5,2) | Yes |  |  |  | LTV at origination (%) |
| `CURRENT_LTV_PCT` | DECIMAL(5,2) | Yes |  |  |  | Current LTV (%) |
| `TIMES_30_DPD_NBR` | SMALLINT | No |  |  | Default 0 | Delinquency history counters |
| `TIMES_60_DPD_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `TIMES_90_DPD_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `DEFERRALS_GRANTED_CNT` | SMALLINT | No |  |  | Default 0 | Loss mitigation history counters |
| `MODIFICATIONS_CNT` | SMALLINT | No |  |  | Default 0 |  |
| `TOTAL_PAYMENTS_RECEIVED_AMT` | DECIMAL(12,2) | No |  |  | Default 0 | Cumulative payment history |
| `TOTAL_INTEREST_PAID_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `TOTAL_FEES_PAID_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `AUTOPAY_IND` | CHAR(1) | No |  |  | Default 'N'; Check [AUTOPAY_IND] IN ('Y','N') | Digital engagement |
| `EBILLING_IND` | CHAR(1) | No |  |  | Default 'N'; Check [EBILLING_IND] IN ('Y','N') |  |
| `PAPERLESS_IND` | CHAR(1) | No |  |  | Default 'N'; Check [PAPERLESS_IND] IN ('Y','N') |  |
| `SERVICER_CD` | VARCHAR(20) | Yes |  |  |  | Portfolio / investor In-house or sub-servicer code |
| `PORTFOLIO_CD` | VARCHAR(20) | Yes |  |  |  | Portfolio or investor code |
| `POOL_CD` | VARCHAR(20) | Yes |  |  |  | ABS securitization pool ID |
| `VINTAGE_MONTH_YYYYMM` | INT | No |  |  |  | Funding month as YYYYMM integer |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_LOAN_BALANCE

Monthly balance snapshot - one row per loan per month-end Use this for all historical portfolio balance reporting

- **Domain:** Loan Servicing
- **Grain:** One row per loan per month-end snapshot
- **Primary Key:** LOAN_BALANCE_SK
- **Foreign Keys:** 3
- **Source DDL:** `data_model/03_fact_loan_servicing.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `LOAN_BALANCE_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK, UQ | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `SNAPSHOT_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE (month-end date) |
| `SNAPSHOT_MONTH_YYYYMM` | INT | No | UQ |  |  | Reporting month as YYYYMM |
| `LOAN_STATUS_SK` | INT | No | FK | DIM_LOAN_STATUS.LOAN_STATUS_SK |  | FK -> DIM_LOAN_STATUS at snapshot |
| `PRINCIPAL_BALANCE_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `INTEREST_BALANCE_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `FEES_BALANCE_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `TOTAL_BALANCE_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `SCHEDULED_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `ACTUAL_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  | Default 0 | Payments received in this month |
| `PRINCIPAL_PAID_AMT` | DECIMAL(10,2) | Yes |  |  | Default 0 |  |
| `INTEREST_PAID_AMT` | DECIMAL(10,2) | Yes |  |  | Default 0 |  |
| `FEES_PAID_AMT` | DECIMAL(10,2) | Yes |  |  | Default 0 |  |
| `DAYS_PAST_DUE_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `DPD_BUCKET_CD` | VARCHAR(10) | Yes |  |  |  | Current, 1-29, 30-59, 60-89, 90-119, 120+, CO |
| `INTEREST_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `VEHICLE_VALUE_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `LTV_PCT` | DECIMAL(5,2) | Yes |  |  |  |  |
| `MONTHS_ON_BOOK_NBR` | SMALLINT | No |  |  |  | MOB = months since FUNDING_DT |
| `REMAINING_TERM_MONTHS_NBR` | SMALLINT | Yes |  |  |  |  |
| `CHARGE_OFF_AMT` | DECIMAL(12,2) | No |  |  | Default 0 | Charge-off in this month |
| `RECOVERY_AMT` | DECIMAL(10,2) | No |  |  | Default 0 | Recovery in this month |
| `MODIFICATION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [MODIFICATION_IND] IN ('Y','N') |  |
| `DEFERRAL_IND` | CHAR(1) | No |  |  | Default 'N'; Check [DEFERRAL_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_ACCOUNT_STATUS_HISTORY

Status transition audit log - one row per status change

- **Domain:** Loan Servicing
- **Grain:** One row per account status change
- **Primary Key:** STATUS_HISTORY_SK
- **Foreign Keys:** 5
- **Source DDL:** `data_model/03_fact_loan_servicing.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `STATUS_HISTORY_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `STATUS_SEQUENCE_NBR` | SMALLINT | No |  |  |  | Sequence number of this change |
| `FROM_STATUS_SK` | INT | Yes | FK | DIM_LOAN_STATUS.LOAN_STATUS_SK |  | FK -> DIM_LOAN_STATUS (prior status) |
| `TO_STATUS_SK` | INT | No | FK | DIM_LOAN_STATUS.LOAN_STATUS_SK |  | FK -> DIM_LOAN_STATUS (new status) |
| `STATUS_CHANGE_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `STATUS_CHANGE_REASON_CD` | VARCHAR(30) | Yes |  |  |  |  |
| `EFFECTIVE_DT` | DATE | No |  |  |  |  |
| `END_DT` | DATE | Yes |  |  |  | NULL = still current status |
| `DAYS_IN_STATUS_NBR` | INT | Yes |  |  |  | Populated when status ends |
| `CHANGED_BY_EMPLOYEE_SK` | INT | Yes | FK | DIM_EMPLOYEE.EMPLOYEE_SK |  | FK -> DIM_EMPLOYEE; NULL if system |
| `SYSTEM_GENERATED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [SYSTEM_GENERATED_IND] IN ('Y','N') |  |
| `NOTES_TXT` | NVARCHAR(1000) | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_RATE_CHANGE

Interest rate modification history

- **Domain:** Loan Servicing
- **Grain:** One row per interest-rate change
- **Primary Key:** RATE_CHANGE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/03_fact_loan_servicing.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `RATE_CHANGE_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `CHANGE_SEQUENCE_NBR` | SMALLINT | No |  |  |  |  |
| `CHANGE_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `CHANGE_REASON_CD` | VARCHAR(30) | Yes |  |  |  | SCRA Rate Cap, Loss Mitigation, Error Correction |
| `PRIOR_RATE_PCT` | DECIMAL(7,4) | No |  |  |  |  |
| `NEW_RATE_PCT` | DECIMAL(7,4) | No |  |  |  |  |
| `EFFECTIVE_DT` | DATE | No |  |  |  |  |
| `PRIOR_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `NEW_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `APPROVED_BY_EMPLOYEE_SK` | INT | Yes |  |  |  | FK -> DIM_EMPLOYEE |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_TITLE_LIEN

Vehicle title and lien perfection tracking

- **Domain:** Loan Servicing
- **Grain:** One row per title/lien record
- **Primary Key:** TITLE_LIEN_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/03_fact_loan_servicing.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `TITLE_LIEN_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `VEHICLE_SK` | INT | No |  |  |  | FK -> DIM_VEHICLE |
| `STATE_CD` | CHAR(2) | No |  |  |  | State where title is issued |
| `TITLE_NBR` | VARCHAR(30) | Yes |  |  |  | DMV title number |
| `LIEN_POSITION_NBR` | SMALLINT | No |  |  | Default 1 | 1=first lien |
| `TITLE_REQUEST_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `TITLE_RECEIVED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `LIEN_PERFECTED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `TITLE_STATUS_CD` | VARCHAR(20) | Yes |  |  |  | Requested, Received, Perfected, Released |
| `ELECTRONIC_TITLE_IND` | CHAR(1) | No |  |  | Default 'N'; Check [ELECTRONIC_TITLE_IND] IN ('Y','N') |  |
| `LIEN_RELEASE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE (at payoff) |
| `TITLE_ISSUE_CD` | VARCHAR(20) | Yes |  |  |  | Clean, Salvage, Rebuilt, Flood, Prior Taxi |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
