# Auto Finance Analytics - Charge-Off And Recovery Data Dictionary

Generated from `data_model/06_fact_charge_off_recovery.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `FACT_CHARGE_OFF` | One row per charged-off loan | 29 | `CHARGE_OFF_SK` | 4 |
| `FACT_RECOVERY` | One row per post-charge-off recovery transaction | 20 | `RECOVERY_SK` | 3 |
| `FACT_RECOVERY_EXPENSE` | One row per recovery expense | 13 | `RECOVERY_EXPENSE_SK` | 0 |
| `FACT_PORTFOLIO_SALE` | One row per charged-off debt sale record | 13 | `PORTFOLIO_SALE_SK` | 0 |

---

## FACT_CHARGE_OFF

One row per charge-off event per loan Standard trigger: 120 days past due

- **Domain:** Charge-Off And Recovery
- **Grain:** One row per charged-off loan
- **Primary Key:** CHARGE_OFF_SK
- **Foreign Keys:** 4
- **Source DDL:** `data_model/06_fact_charge_off_recovery.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `CHARGE_OFF_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK, UQ | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `CHARGE_OFF_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `CHARGE_OFF_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | First Party, Skip, Bankruptcy, Repossession, Fraud, Total Loss |
| `CHARGE_OFF_REASON_CD` | VARCHAR(30) | Yes |  |  |  | 120 DPD, BK Discharged, Skip, Fraud, Total Loss |
| `PRINCIPAL_CHARGED_OFF_AMT` | DECIMAL(12,2) | No |  |  |  |  |
| `INTEREST_CHARGED_OFF_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `FEES_CHARGED_OFF_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `TOTAL_CHARGED_OFF_AMT` | DECIMAL(12,2) | No |  |  |  | = Principal + Interest + Fees |
| `ACCRUED_INTEREST_AT_CO_AMT` | DECIMAL(10,2) | No |  |  | Default 0 |  |
| `VEHICLE_REPOSSESSED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [VEHICLE_REPOSSESSED_IND] IN ('Y','N') |  |
| `VEHICLE_VALUE_AT_CO_AMT` | DECIMAL(10,2) | Yes |  |  |  | Estimated vehicle value at charge-off USD |
| `DEFICIENCY_BALANCE_AMT` | DECIMAL(12,2) | Yes |  |  |  | Balance - vehicle value |
| `DAYS_PAST_DUE_AT_CO_NBR` | SMALLINT | No |  |  |  |  |
| `MONTHS_ON_BOOK_AT_CO_NBR` | SMALLINT | No |  |  |  |  |
| `ORIGINAL_LOAN_AMOUNT_AMT` | DECIMAL(12,2) | No |  |  |  | For severity calculation |
| `CREDIT_TIER_SK` | INT | Yes | FK | DIM_CREDIT_TIER.CREDIT_TIER_SK |  | FK -> DIM_CREDIT_TIER at origination |
| `VINTAGE_MONTH_YYYYMM` | INT | No |  |  |  |  |
| `STATE_CD` | CHAR(2) | Yes |  |  |  |  |
| `BANKRUPTCY_PENDING_IND` | CHAR(1) | No |  |  | Default 'N'; Check [BANKRUPTCY_PENDING_IND] IN ('Y','N') |  |
| `PRIOR_DEFERRALS_CNT` | SMALLINT | No |  |  | Default 0 |  |
| `PRIOR_MODIFICATIONS_CNT` | SMALLINT | No |  |  | Default 0 |  |
| `APPROVED_BY_EMPLOYEE_SK` | INT | Yes | FK | DIM_EMPLOYEE.EMPLOYEE_SK |  | FK -> DIM_EMPLOYEE |
| `CHARGED_OFF_TO_CD` | VARCHAR(20) | Yes |  |  |  | Internal Recovery, Third Party Sale, Attorney |
| `ACCOUNT_ASSIGNED_TO_NM` | NVARCHAR(100) | Yes |  |  |  | Agency or attorney assigned |
| `FICO_SCORE_AT_CO_NBR` | SMALLINT | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_RECOVERY

Post-charge-off recovery transactions Multiple rows per charge-off (recoveries trickle in over time)

- **Domain:** Charge-Off And Recovery
- **Grain:** One row per post-charge-off recovery transaction
- **Primary Key:** RECOVERY_SK
- **Foreign Keys:** 3
- **Source DDL:** `data_model/06_fact_charge_off_recovery.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `RECOVERY_SK` | INT | No | PK |  | Identity |  |
| `CHARGE_OFF_SK` | INT | No | FK | FACT_CHARGE_OFF.CHARGE_OFF_SK |  | FK -> FACT_CHARGE_OFF |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `RECOVERY_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `RECOVERY_TYPE_CD` | VARCHAR(30) | No |  |  |  | Direct Payment, Repo Sale, Insurance, GAP, BK Trustee, Tax Intercept, Wage Garnishment |
| `RECOVERY_CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  | Internal, First Party Agency, Third Party Agency, Attorney, Portfolio Sale |
| `RECOVERY_AMOUNT_AMT` | DECIMAL(10,2) | No |  |  |  | Gross recovery USD |
| `RECOVERY_EXPENSE_AMT` | DECIMAL(8,2) | No |  |  | Default 0 | Direct expenses to collect USD |
| `NET_RECOVERY_AMT` | Computed | Computed |  |  | AS ([RECOVERY_AMOUNT_AMT] - [RECOVERY_EXPENSE_AMT]) PERSISTED |  |
| `AGENCY_FEE_PCT` | DECIMAL(5,2) | Yes |  |  |  | Agency contingency fee (%) |
| `AGENCY_FEE_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `COLLECTOR_AGENCY_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `ASSIGNED_COLLECTOR_SK` | INT | Yes |  |  |  | FK -> DIM_EMPLOYEE (if in-house) |
| `MONTHS_SINCE_CHARGE_OFF_NBR` | SMALLINT | No |  |  |  | Seasoning at time of recovery |
| `CUMULATIVE_RECOVERY_AMT` | DECIMAL(12,2) | Yes |  |  |  | Running total (updated by ETL) |
| `RECOVERY_RATE_PCT` | DECIMAL(5,2) | Yes |  |  |  | Cumulative recovery % of charge-off |
| `PAYMENT_APPLIED_TO_CD` | VARCHAR(20) | Yes |  |  |  | Principal, Interest, Fees, Expense |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_RECOVERY_EXPENSE

Itemized recovery costs (legal fees, repo, skip trace, etc.)

- **Domain:** Charge-Off And Recovery
- **Grain:** One row per recovery expense
- **Primary Key:** RECOVERY_EXPENSE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/06_fact_charge_off_recovery.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `RECOVERY_EXPENSE_SK` | INT | No | PK |  | Identity |  |
| `CHARGE_OFF_SK` | INT | No |  |  |  | FK -> FACT_CHARGE_OFF |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `EXPENSE_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `EXPENSE_TYPE_CD` | VARCHAR(30) | No |  |  |  | Attorney Fees, Court Costs, Repo Fee, Storage, Transport, Skip Trace |
| `EXPENSE_AMOUNT_AMT` | DECIMAL(8,2) | No |  |  |  |  |
| `VENDOR_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `INVOICE_NBR` | VARCHAR(30) | Yes |  |  |  |  |
| `RECOVERABLE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [RECOVERABLE_IND] IN ('Y','N') |  |
| `RECOVERED_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_PORTFOLIO_SALE

Charged-off debt portfolio/bulk sale events

- **Domain:** Charge-Off And Recovery
- **Grain:** One row per charged-off debt sale record
- **Primary Key:** PORTFOLIO_SALE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/06_fact_charge_off_recovery.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PORTFOLIO_SALE_SK` | INT | No | PK |  | Identity |  |
| `CHARGE_OFF_SK` | INT | No |  |  |  | FK -> FACT_CHARGE_OFF |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `SALE_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `BUYER_NM` | NVARCHAR(100) | No |  |  |  | Debt buyer name |
| `SALE_POOL_ID` | VARCHAR(30) | No |  |  |  | Sale pool / tranche identifier |
| `FACE_VALUE_AMT` | DECIMAL(12,2) | No |  |  |  | Face value of debt sold USD |
| `SALE_PRICE_AMT` | DECIMAL(12,2) | No |  |  |  | Actual sale proceeds USD |
| `SALE_RATE_PCT` | Computed | Computed |  |  | AS (CAST([SALE_PRICE_AMT] AS DECIMAL(12,4)) / NULLIF([FACE_VALUE_AMT],0) * 100) PERSISTED | Cents on dollar |
| `MONTHS_SINCE_CHARGE_OFF_NBR` | SMALLINT | No |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
