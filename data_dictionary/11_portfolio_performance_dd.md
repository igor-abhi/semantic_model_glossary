# Auto Finance Analytics - Portfolio Performance Data Dictionary

Generated from `data_model/11_fact_portfolio_performance.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `FACT_PORTFOLIO_SNAPSHOT` | One row per month-end portfolio segment | 52 | `PORTFOLIO_SNAPSHOT_SK` | 3 |
| `FACT_VINTAGE_PERFORMANCE` | One row per vintage, MOB, product/tier/channel segment | 30 | `VINTAGE_PERFORMANCE_SK` | 0 |
| `FACT_PREPAYMENT` | One row per prepayment/payoff event | 21 | `PREPAYMENT_SK` | 0 |
| `FACT_LOSS_FORECAST` | One row per forecast run, period, segment, and scenario | 24 | `LOSS_FORECAST_SK` | 0 |

---

## FACT_PORTFOLIO_SNAPSHOT

Monthly aggregate snapshot per portfolio segment Pre-aggregated for dashboard and investor reporting

- **Domain:** Portfolio Performance
- **Grain:** One row per month-end portfolio segment
- **Primary Key:** PORTFOLIO_SNAPSHOT_SK
- **Foreign Keys:** 3
- **Source DDL:** `data_model/11_fact_portfolio_performance.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PORTFOLIO_SNAPSHOT_SK` | INT | No | PK |  | Identity |  |
| `SNAPSHOT_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE (month-end) |
| `SNAPSHOT_MONTH_YYYYMM` | INT | No |  |  |  |  |
| `PORTFOLIO_CD` | VARCHAR(20) | Yes |  |  |  | Portfolio or investor code |
| `PRODUCT_SK` | INT | Yes | FK | DIM_PRODUCT.PRODUCT_SK |  | FK -> DIM_PRODUCT (NULL = all products) |
| `CREDIT_TIER_SK` | INT | Yes | FK | DIM_CREDIT_TIER.CREDIT_TIER_SK |  | FK -> DIM_CREDIT_TIER (NULL = all tiers) |
| `STATE_CD` | CHAR(2) | Yes |  |  |  | NULL = national total |
| `CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  |  |
| `VEHICLE_CONDITION_CD` | VARCHAR(5) | Yes |  |  |  | New, Used; NULL = combined |
| `ACTIVE_ACCOUNT_CNT` | INT | No |  |  | Default 0 | Volume |
| `TOTAL_PRINCIPAL_BALANCE_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `TOTAL_BALANCE_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `AVERAGE_BALANCE_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `AVERAGE_ORIGINAL_BALANCE_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `WEIGHTED_AVG_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Rate / term averages |
| `WEIGHTED_AVG_TERM_MONTHS_NBR` | DECIMAL(6,2) | Yes |  |  |  |  |
| `WEIGHTED_AVG_REMAINING_TERM_NBR` | DECIMAL(6,2) | Yes |  |  |  |  |
| `WEIGHTED_AVG_LTV_PCT` | DECIMAL(5,2) | Yes |  |  |  |  |
| `WEIGHTED_AVG_PTI_PCT` | DECIMAL(5,2) | Yes |  |  |  |  |
| `WEIGHTED_AVG_FICO_NBR` | DECIMAL(5,1) | Yes |  |  |  |  |
| `NEW_ORIGINATIONS_CNT` | INT | No |  |  | Default 0 | Monthly flow |
| `NEW_ORIGINATIONS_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `PAYOFFS_CNT` | INT | No |  |  | Default 0 |  |
| `PAYOFFS_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `CHARGE_OFFS_CNT` | INT | No |  |  | Default 0 | Charge-off and recovery |
| `GROSS_CHARGE_OFF_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `RECOVERY_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `NET_CHARGE_OFF_AMT` | Computed | Computed |  |  | AS ([GROSS_CHARGE_OFF_AMT] - [RECOVERY_AMT]) PERSISTED |  |
| `GROSS_LOSS_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Annualized gross CO / avg balance |
| `NET_LOSS_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Annualized net CO / avg balance |
| `DELINQUENCY_30_CNT` | INT | No |  |  | Default 0 | Delinquency |
| `DELINQUENCY_30_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `DELINQUENCY_60_CNT` | INT | No |  |  | Default 0 |  |
| `DELINQUENCY_60_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `DELINQUENCY_90_CNT` | INT | No |  |  | Default 0 |  |
| `DELINQUENCY_90_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `DELINQUENCY_30_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | 30+ DPD accounts / total accounts |
| `DELINQUENCY_60_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `DELINQUENCY_90_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `DELINQUENCY_30_BAL_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | 30+ DPD balance / total balance |
| `BANKRUPTCY_ACTIVE_CNT` | INT | No |  |  | Default 0 | Special status counts |
| `REPOSSESSION_ACTIVE_CNT` | INT | No |  |  | Default 0 |  |
| `DEFERRAL_ACTIVE_CNT` | INT | No |  |  | Default 0 |  |
| `PREPAYMENT_CNT` | INT | No |  |  | Default 0 | Prepayment |
| `PREPAYMENT_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `SCHEDULED_PRINCIPAL_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `ACTUAL_PRINCIPAL_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `CPR_PCT` | DECIMAL(7,4) | Yes |  |  |  | Conditional Prepayment Rate (annualized) |
| `SMM_PCT` | DECIMAL(7,4) | Yes |  |  |  | Single Monthly Mortality |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_VINTAGE_PERFORMANCE

Vintage cohort performance curves One row per vintage per months-on-book observation

- **Domain:** Portfolio Performance
- **Grain:** One row per vintage, MOB, product/tier/channel segment
- **Primary Key:** VINTAGE_PERFORMANCE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/11_fact_portfolio_performance.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `VINTAGE_PERFORMANCE_SK` | INT | No | PK |  | Identity |  |
| `VINTAGE_MONTH_YYYYMM` | INT | No | UQ |  |  | Funding cohort month |
| `PERFORMANCE_MONTH_YYYYMM` | INT | No |  |  |  | Observation month |
| `MONTHS_SEASONED_NBR` | SMALLINT | No | UQ |  |  | MOB = obs month - vintage month |
| `PRODUCT_SK` | INT | Yes |  |  |  | FK -> DIM_PRODUCT |
| `CREDIT_TIER_SK` | INT | Yes | UQ |  |  | FK -> DIM_CREDIT_TIER |
| `CHANNEL_CD` | VARCHAR(20) | Yes | UQ |  |  |  |
| `ORIGINAL_ACCOUNT_CNT` | INT | No |  |  | Default 0 | Cohort counts |
| `ORIGINAL_BALANCE_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `ACTIVE_ACCOUNT_CNT` | INT | No |  |  | Default 0 |  |
| `OUTSTANDING_BALANCE_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `CUMULATIVE_CHARGE_OFF_CNT` | INT | No |  |  | Default 0 | Cumulative performance |
| `CUMULATIVE_GROSS_LOSS_AMT` | DECIMAL(18,2) | No |  |  | Default 0 |  |
| `CUMULATIVE_RECOVERY_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `CUMULATIVE_NET_LOSS_AMT` | Computed | Computed |  |  | AS ([CUMULATIVE_GROSS_LOSS_AMT] - [CUMULATIVE_RECOVERY_AMT]) PERSISTED |  |
| `CUMULATIVE_GROSS_LOSS_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Cumul gross loss / original balance |
| `CUMULATIVE_NET_LOSS_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `PERIOD_CHARGE_OFF_CNT` | INT | No |  |  | Default 0 | Period performance |
| `PERIOD_GROSS_LOSS_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `PERIOD_NET_LOSS_AMT` | DECIMAL(12,2) | No |  |  | Default 0 |  |
| `DELINQUENCY_30_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Delinquency at this MOB |
| `DELINQUENCY_60_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `DELINQUENCY_90_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `CUMULATIVE_PREPAYMENT_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Prepayment at this MOB |
| `PERIOD_CPR_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `WEIGHTED_AVG_FICO_NBR` | DECIMAL(5,1) | Yes |  |  |  | Credit quality at this MOB |
| `WEIGHTED_AVG_LTV_PCT` | DECIMAL(5,2) | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_PREPAYMENT

Individual prepayment and payoff events Used to compute CPR/SMM at account level

- **Domain:** Portfolio Performance
- **Grain:** One row per prepayment/payoff event
- **Primary Key:** PREPAYMENT_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/11_fact_portfolio_performance.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PREPAYMENT_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `PREPAYMENT_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `PREPAYMENT_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Full Payoff, Curtailment, Refinance Payoff, Insurance |
| `PREPAYMENT_REASON_CD` | VARCHAR(30) | Yes |  |  |  | Sale of Vehicle, Refinance, Cash, Insurance Payoff, Total Loss |
| `MONTHS_ON_BOOK_NBR` | SMALLINT | No |  |  |  |  |
| `ORIGINAL_TERM_MONTHS_NBR` | SMALLINT | No |  |  |  |  |
| `REMAINING_TERM_MONTHS_NBR` | SMALLINT | No |  |  |  |  |
| `ORIGINAL_BALANCE_AMT` | DECIMAL(12,2) | No |  |  |  |  |
| `PAYOFF_BALANCE_AMT` | DECIMAL(12,2) | No |  |  |  |  |
| `PREPAYMENT_AMOUNT_AMT` | DECIMAL(12,2) | No |  |  |  |  |
| `SCHEDULED_PRINCIPAL_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `UNSCHEDULED_PRINCIPAL_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `SMM_PCT` | DECIMAL(7,4) | Yes |  |  |  | Single Monthly Mortality for this account |
| `CREDIT_TIER_SK` | INT | Yes |  |  |  | FK -> DIM_CREDIT_TIER |
| `VINTAGE_MONTH_YYYYMM` | INT | No |  |  |  |  |
| `CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  |  |
| `NEW_LENDER_NM` | NVARCHAR(100) | Yes |  |  |  | Refinancing lender (if known) |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_LOSS_FORECAST

CECL / IFRS 9 expected credit loss projections Scenario-based forward-looking loss estimates

- **Domain:** Portfolio Performance
- **Grain:** One row per forecast run, period, segment, and scenario
- **Primary Key:** LOSS_FORECAST_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/11_fact_portfolio_performance.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `LOSS_FORECAST_SK` | INT | No | PK |  | Identity |  |
| `FORECAST_RUN_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE: when model was run |
| `FORECAST_VERSION_CD` | VARCHAR(20) | No |  |  |  | Version label for this forecast run |
| `FORECAST_PERIOD_YYYYMM` | INT | No |  |  |  | Month being forecasted |
| `PORTFOLIO_CD` | VARCHAR(20) | Yes |  |  |  |  |
| `PRODUCT_SK` | INT | Yes |  |  |  | FK -> DIM_PRODUCT |
| `CREDIT_TIER_SK` | INT | Yes |  |  |  | FK -> DIM_CREDIT_TIER |
| `VINTAGE_MONTH_YYYYMM` | INT | Yes |  |  |  | NULL = all vintages combined |
| `MONTHS_SEASONED_NBR` | SMALLINT | Yes |  |  |  | MOB at forecast period |
| `FORECAST_BALANCE_AMT` | DECIMAL(18,2) | Yes |  |  |  | Forecast amounts |
| `FORECAST_GROSS_LOSS_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `FORECAST_RECOVERY_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `FORECAST_NET_LOSS_AMT` | Computed | Computed |  |  | AS ([FORECAST_GROSS_LOSS_AMT] - [FORECAST_RECOVERY_AMT]) PERSISTED |  |
| `FORECAST_LOSS_RATE_PCT` | DECIMAL(7,4) | Yes |  |  |  |  |
| `PD_ESTIMATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | CECL components Probability of Default (%) |
| `LGD_ESTIMATE_PCT` | DECIMAL(7,4) | Yes |  |  |  | Loss Given Default (%) |
| `EAD_AMT` | DECIMAL(18,2) | Yes |  |  |  | Exposure at Default USD |
| `EXPECTED_CREDIT_LOSS_AMT` | Computed | Computed |  |  | AS ( CAST([PD_ESTIMATE_PCT]/100.0 AS DECIMAL(18,6)) * CAST([LGD_ESTIMATE_PCT]/100.0 AS DECIMAL(18,6)) * [EAD_AMT] ) PERSISTED | ECL = PD x LGD x EAD |
| `MODEL_CD` | VARCHAR(30) | Yes |  |  |  |  |
| `SCENARIO_CD` | VARCHAR(20) | Yes |  |  |  | Base, Adverse, Severely Adverse |
| `MACROECONOMIC_ASSUMPTIONS_TXT` | NVARCHAR(1000) | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
