# Auto Finance Analytics - Origination Data Dictionary

Generated from `data_model/02_fact_origination.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `FACT_LOAN_APPLICATION` | One row per credit application submitted | 46 | `LOAN_APPLICATION_SK` | 9 |
| `FACT_CREDIT_DECISION` | One row per decision event per application | 34 | `CREDIT_DECISION_SK` | 5 |
| `FACT_CREDIT_BUREAU_INQUIRY` | One row per credit bureau pull per application/customer | 28 | `INQUIRY_SK` | 3 |
| `FACT_DEALER_RESERVE` | One row per dealer reserve record per funded application | 17 | `DEALER_RESERVE_SK` | 3 |

---

## FACT_LOAN_APPLICATION

One row per credit application submitted

- **Domain:** Origination
- **Grain:** One row per credit application submitted
- **Primary Key:** LOAN_APPLICATION_SK
- **Foreign Keys:** 9
- **Source DDL:** `data_model/02_fact_origination.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `LOAN_APPLICATION_SK` | INT | No | PK |  | Identity |  |
| `APPLICATION_ID` | VARCHAR(30) | No | UQ |  |  | Source system application ID (unique) |
| `APPLICATION_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: date submitted |
| `APPLICATION_TIME_TM` | TIME(0) | Yes |  |  |  | Time of day application was submitted |
| `DEALER_SK` | INT | No | FK | DIM_DEALER.DEALER_SK |  | FK -> DIM_DEALER |
| `BORROWER_CUST_SK` | INT | No | FK | DIM_CUSTOMER.CUSTOMER_SK |  | FK -> DIM_CUSTOMER (primary borrower) |
| `COBORROWER_CUST_SK` | INT | Yes | FK | DIM_CUSTOMER.CUSTOMER_SK |  | FK -> DIM_CUSTOMER (co-borrower; NULL if none) |
| `VEHICLE_SK` | INT | No | FK | DIM_VEHICLE.VEHICLE_SK |  | FK -> DIM_VEHICLE |
| `PRODUCT_SK` | INT | No | FK | DIM_PRODUCT.PRODUCT_SK |  | FK -> DIM_PRODUCT |
| `CREDIT_TIER_SK` | INT | Yes | FK | DIM_CREDIT_TIER.CREDIT_TIER_SK |  | FK -> DIM_CREDIT_TIER (assigned after decision) |
| `CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  | Dealer, Online, Direct, Indirect, Captive |
| `APPLICATION_SOURCE_CD` | VARCHAR(30) | Yes |  |  |  | DealerSocket, RouteOne, CUDL, Direct Portal |
| `VEHICLE_CONDITION_CD` | VARCHAR(5) | Yes |  |  | Check [VEHICLE_CONDITION_CD] IN ('New','Used','CPO') |  |
| `VEHICLE_PURCHASE_PRICE_AMT` | DECIMAL(10,2) | Yes |  |  |  | Agreed vehicle purchase price USD |
| `TRADE_IN_VALUE_AMT` | DECIMAL(10,2) | Yes |  |  |  | Trade-in allowance USD |
| `TRADE_IN_PAYOFF_AMT` | DECIMAL(10,2) | Yes |  |  |  | Existing lien payoff on trade-in USD |
| `TRADE_IN_EQUITY_AMT` | DECIMAL(10,2) | Yes |  |  |  | Net trade equity = value - payoff |
| `DOWN_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Cash down payment USD |
| `AMOUNT_FINANCED_AMT` | DECIMAL(10,2) | Yes |  |  |  | Requested loan amount USD |
| `REQUESTED_TERM_MONTHS_NBR` | SMALLINT | Yes |  |  |  | Requested loan term in months |
| `REQUESTED_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Interest rate requested by dealer |
| `BUY_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Lender buy rate offered |
| `DEALER_RESERVE_AMT` | DECIMAL(10,2) | Yes |  |  |  | Dealer markup/participation USD |
| `APR_PCT` | DECIMAL(7,4) | Yes |  |  |  | Annual Percentage Rate (Reg Z) |
| `ESTIMATED_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Estimated monthly payment USD |
| `BORROWER_FICO_SCORE_NBR` | SMALLINT | Yes |  |  |  | Primary borrower FICO at application |
| `COBORROWER_FICO_SCORE_NBR` | SMALLINT | Yes |  |  |  | Co-borrower FICO at application |
| `BORROWER_INCOME_AMT` | DECIMAL(10,2) | Yes |  |  |  | Borrower verified monthly gross income USD |
| `COBORROWER_INCOME_AMT` | DECIMAL(10,2) | Yes |  |  |  | Co-borrower verified monthly gross income USD |
| `TOTAL_INCOME_AMT` | DECIMAL(10,2) | Yes |  |  |  | Combined household monthly income USD |
| `DEBT_TO_INCOME_PCT` | DECIMAL(5,2) | Yes |  |  |  | DTI ratio at application (%) |
| `PAYMENT_TO_INCOME_PCT` | DECIMAL(5,2) | Yes |  |  |  | PTI ratio at application (%) |
| `LOAN_TO_VALUE_PCT` | DECIMAL(5,2) | Yes |  |  |  | LTV = amount financed / vehicle value (%) |
| `BACKEND_PRODUCT_CD` | VARCHAR(30) | Yes |  |  |  | F&I product bundle code |
| `BACKEND_PRODUCT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Total F&I backend products financed USD |
| `APPLICATION_STATUS_CD` | VARCHAR(20) | No |  |  |  | Pending, Approved, Declined, Countered, Withdrawn, Funded |
| `DECISION_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: date of credit decision |
| `FUNDED_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: date loan funded; NULL if not funded |
| `LOAN_ACCOUNT_SK` | INT | Yes |  |  |  | FK -> FACT_LOAN_ACCOUNT; NULL if not funded |
| `STIPULATIONS_CNT` | SMALLINT | Yes |  |  | Default 0 | Number of conditions required |
| `STIP_CLEARED_CNT` | SMALLINT | Yes |  |  | Default 0 | Number of conditions cleared |
| `TIME_TO_DECISION_HOURS_NBR` | DECIMAL(6,2) | Yes |  |  |  | Hours from submission to decision |
| `TIME_TO_FUND_HOURS_NBR` | DECIMAL(6,2) | Yes |  |  |  | Hours from approval to funding |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_CREDIT_DECISION

One row per decision event per application (Initial, counter, re-decision each get a row)

- **Domain:** Origination
- **Grain:** One row per decision event per application
- **Primary Key:** CREDIT_DECISION_SK
- **Foreign Keys:** 5
- **Source DDL:** `data_model/02_fact_origination.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `CREDIT_DECISION_SK` | INT | No | PK |  | Identity |  |
| `LOAN_APPLICATION_SK` | INT | No | FK | FACT_LOAN_APPLICATION.LOAN_APPLICATION_SK |  | FK -> FACT_LOAN_APPLICATION |
| `DECISION_SEQUENCE_NBR` | SMALLINT | No |  |  | Default 1 | 1=first decision, 2=re-decision |
| `DECISION_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `DECISION_TIME_TM` | TIME(0) | Yes |  |  |  |  |
| `UNDERWRITER_EMPLOYEE_SK` | INT | Yes | FK | DIM_EMPLOYEE.EMPLOYEE_SK |  | FK -> DIM_EMPLOYEE; NULL if auto-decisioned |
| `DECISION_METHOD_CD` | VARCHAR(15) | Yes |  |  |  | Auto, Manual, Override |
| `DECISION_CD` | VARCHAR(20) | No |  |  |  | Approved, Declined, Countered, Pended |
| `APPROVED_AMOUNT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Approved loan amount USD |
| `APPROVED_TERM_MONTHS_NBR` | SMALLINT | Yes |  |  |  |  |
| `APPROVED_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Approved buy rate (%) |
| `MAX_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Maximum allowable contract rate (%) |
| `CREDIT_TIER_SK` | INT | Yes | FK | DIM_CREDIT_TIER.CREDIT_TIER_SK |  | FK -> DIM_CREDIT_TIER |
| `SCORECARD_SCORE_NBR` | SMALLINT | Yes |  |  |  | Internal model score |
| `SCORECARD_VERSION_CD` | VARCHAR(20) | Yes |  |  |  | Scorecard version used |
| `FICO_SCORE_USED_NBR` | SMALLINT | Yes |  |  |  | FICO score used in decision |
| `BUREAU_PULLED_CD` | VARCHAR(20) | Yes |  |  |  | Equifax, Experian, TransUnion, Tri-Merge |
| `DECLINE_REASON_1_CD` | VARCHAR(30) | Yes |  |  |  | Primary adverse action reason |
| `DECLINE_REASON_2_CD` | VARCHAR(30) | Yes |  |  |  | Secondary adverse action reason |
| `DECLINE_REASON_3_CD` | VARCHAR(30) | Yes |  |  |  | Tertiary adverse action reason |
| `ADVERSE_ACTION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [ADVERSE_ACTION_IND] IN ('Y','N') |  |
| `ADVERSE_ACTION_SENT_DT_SK` | INT | Yes | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: ECOA 30-day SLA date |
| `COUNTER_LTV_PCT` | DECIMAL(5,2) | Yes |  |  |  | Counter-offer LTV requirement |
| `COUNTER_DOWN_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Counter-offer down payment required |
| `STIPULATION_1_CD` | VARCHAR(50) | Yes |  |  |  | Required condition 1 |
| `STIPULATION_2_CD` | VARCHAR(50) | Yes |  |  |  |  |
| `STIPULATION_3_CD` | VARCHAR(50) | Yes |  |  |  |  |
| `EXCEPTION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [EXCEPTION_IND] IN ('Y','N') |  |
| `EXCEPTION_REASON_TXT` | NVARCHAR(500) | Yes |  |  |  |  |
| `OVERRIDE_REASON_TXT` | NVARCHAR(500) | Yes |  |  |  |  |
| `ECOA_CODE_CD` | VARCHAR(5) | Yes |  |  |  | ECOA designator (I=Individual, J=Joint, etc.) |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_CREDIT_BUREAU_INQUIRY

One row per credit bureau pull per application

- **Domain:** Origination
- **Grain:** One row per credit bureau pull per application/customer
- **Primary Key:** INQUIRY_SK
- **Foreign Keys:** 3
- **Source DDL:** `data_model/02_fact_origination.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `INQUIRY_SK` | INT | No | PK |  | Identity |  |
| `LOAN_APPLICATION_SK` | INT | No | FK | FACT_LOAN_APPLICATION.LOAN_APPLICATION_SK |  | FK -> FACT_LOAN_APPLICATION |
| `CUSTOMER_SK` | INT | No | FK | DIM_CUSTOMER.CUSTOMER_SK |  | FK -> DIM_CUSTOMER |
| `INQUIRY_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `BUREAU_CD` | VARCHAR(20) | No |  |  |  | EFX, EXP, TU |
| `INQUIRY_TYPE_CD` | VARCHAR(15) | Yes |  |  |  | Hard, Soft |
| `FICO_SCORE_NBR` | SMALLINT | Yes |  |  |  |  |
| `FICO_MODEL_VERSION_CD` | VARCHAR(20) | Yes |  |  |  | FICO 8, FICO Auto 8, FICO 9, VantageScore 4 |
| `REASON_CODE_1_CD` | VARCHAR(10) | Yes |  |  |  | Score factor codes |
| `REASON_CODE_2_CD` | VARCHAR(10) | Yes |  |  |  |  |
| `REASON_CODE_3_CD` | VARCHAR(10) | Yes |  |  |  |  |
| `REASON_CODE_4_CD` | VARCHAR(10) | Yes |  |  |  |  |
| `TOTAL_TRADELINES_CNT` | SMALLINT | Yes |  |  |  |  |
| `OPEN_TRADELINES_CNT` | SMALLINT | Yes |  |  |  |  |
| `DEROGATORY_TRADELINES_CNT` | SMALLINT | Yes |  |  |  |  |
| `PRIOR_BANKRUPTCY_IND` | CHAR(1) | Yes |  |  | Check [PRIOR_BANKRUPTCY_IND] IN ('Y','N') |  |
| `PRIOR_REPOSSESSION_IND` | CHAR(1) | Yes |  |  | Check [PRIOR_REPOSSESSION_IND] IN ('Y','N') |  |
| `OLDEST_TRADELINE_MONTHS_NBR` | SMALLINT | Yes |  |  |  | Age of oldest tradeline in months |
| `TOTAL_AUTO_TRADELINES_CNT` | SMALLINT | Yes |  |  |  |  |
| `DELINQUENT_AUTO_TRADELINES_CNT` | SMALLINT | Yes |  |  |  |  |
| `REVOLVING_UTILIZATION_PCT` | DECIMAL(5,2) | Yes |  |  |  | Revolving credit utilization (%) |
| `TOTAL_BALANCE_AMT` | DECIMAL(12,2) | Yes |  |  |  | Total outstanding balance from bureau |
| `MONTHLY_OBLIGATION_AMT` | DECIMAL(10,2) | Yes |  |  |  | Total monthly debt obligations from bureau |
| `INQUIRY_RESPONSE_CD` | VARCHAR(15) | Yes |  |  |  | Hit, No Hit, Thin File, Frozen |
| `RAW_REPORT_ID` | VARCHAR(50) | Yes |  |  |  | Bureau report reference ID |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_DEALER_RESERVE

Dealer markup / participation tracking per funded loan

- **Domain:** Origination
- **Grain:** One row per dealer reserve record per funded application
- **Primary Key:** DEALER_RESERVE_SK
- **Foreign Keys:** 3
- **Source DDL:** `data_model/02_fact_origination.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `DEALER_RESERVE_SK` | INT | No | PK |  | Identity |  |
| `LOAN_APPLICATION_SK` | INT | No | FK | FACT_LOAN_APPLICATION.LOAN_APPLICATION_SK |  | FK -> FACT_LOAN_APPLICATION |
| `DEALER_SK` | INT | No | FK | DIM_DEALER.DEALER_SK |  | FK -> DIM_DEALER |
| `FUNDED_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE |
| `BUY_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Lender buy rate (%) |
| `CONTRACT_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Customer contract rate (%) |
| `DEALER_MARKUP_PCT` | DECIMAL(7,4) | Yes |  |  |  | Rate spread = contract - buy (%) |
| `DEALER_RESERVE_METHOD_CD` | VARCHAR(20) | Yes |  |  |  | Flat, Spread, Per Point |
| `DEALER_RESERVE_AMT` | DECIMAL(10,2) | Yes |  |  |  | Total dealer reserve earned USD |
| `DEALER_RESERVE_PAID_AMT` | DECIMAL(10,2) | Yes |  |  | Default 0 | Amount paid to dealer USD |
| `DEALER_RESERVE_HELD_AMT` | DECIMAL(10,2) | Yes |  |  | Default 0 | Held pending clawback period USD |
| `CLAWBACK_PERIOD_MONTHS_NBR` | SMALLINT | Yes |  |  |  | Clawback window in months |
| `CLAWBACK_AMOUNT_AMT` | DECIMAL(10,2) | Yes |  |  | Default 0 | Amount clawed back USD |
| `RESERVE_PAID_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: payment to dealer |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
