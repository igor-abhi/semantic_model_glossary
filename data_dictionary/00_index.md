# Auto Finance Analytics - Data Dictionary Index

This data dictionary is generated from the SQL Server DDL in `data_model/`. It complements the semantic layer by giving an LLM or analyst exact column-level schema context.

## How To Use

1. Start with `semantic_layer/00_overview.md` through `semantic_layer/04_query_patterns.md` for business interpretation and query rules.
2. Load the relevant domain data dictionary file below for exact fields, data types, keys, and references.
3. Use `data_model/12_foreign_keys.sql` as the physical source of truth for FK constraints.

## Dictionary Files

| File | Domain | Source DDL | Tables | Columns |
|---|---|---|---:|---:|
| [01_dimensions_dd.md](01_dimensions_dd.md) | Shared Dimensions | `data_model/01_dim_tables.sql` | 10 | 212 |
| [02_origination_dd.md](02_origination_dd.md) | Origination | `data_model/02_fact_origination.sql` | 4 | 125 |
| [03_loan_servicing_dd.md](03_loan_servicing_dd.md) | Loan Servicing | `data_model/03_fact_loan_servicing.sql` | 5 | 132 |
| [04_payments_dd.md](04_payments_dd.md) | Payments | `data_model/04_fact_payments.sql` | 5 | 95 |
| [05_delinquency_collections_dd.md](05_delinquency_collections_dd.md) | Delinquency And Collections | `data_model/05_fact_delinquency_collections.sql` | 6 | 121 |
| [06_charge_off_recovery_dd.md](06_charge_off_recovery_dd.md) | Charge-Off And Recovery | `data_model/06_fact_charge_off_recovery.sql` | 4 | 75 |
| [07_repossession_dd.md](07_repossession_dd.md) | Repossession | `data_model/07_fact_repossession.sql` | 5 | 99 |
| [08_bankruptcy_dd.md](08_bankruptcy_dd.md) | Bankruptcy | `data_model/08_fact_bankruptcy.sql` | 5 | 104 |
| [09_insurance_dd.md](09_insurance_dd.md) | Insurance | `data_model/09_fact_insurance.sql` | 4 | 85 |
| [10_credit_bureau_dd.md](10_credit_bureau_dd.md) | Credit Bureau | `data_model/10_fact_credit_bureau.sql` | 4 | 77 |
| [11_portfolio_performance_dd.md](11_portfolio_performance_dd.md) | Portfolio Performance | `data_model/11_fact_portfolio_performance.sql` | 4 | 127 |

## Master Table Index

| Table | Domain | Grain | Columns | Primary Key | Source |
|---|---|---|---:|---|---|
| `DIM_DATE` | Shared Dimensions | Calendar and fiscal date dimension | 22 | `DATE_SK` | `data_model/01_dim_tables.sql` |
| `DIM_CUSTOMER` | Shared Dimensions | Borrower and co-borrower master (SCD Type 2) | 38 | `CUSTOMER_SK` | `data_model/01_dim_tables.sql` |
| `DIM_VEHICLE` | Shared Dimensions | Vehicle / collateral master | 29 | `VEHICLE_SK` | `data_model/01_dim_tables.sql` |
| `DIM_DEALER` | Shared Dimensions | Dealership / origination partner master (SCD Type 2) | 29 | `DEALER_SK` | `data_model/01_dim_tables.sql` |
| `DIM_PRODUCT` | Shared Dimensions | Loan product type definitions | 20 | `PRODUCT_SK` | `data_model/01_dim_tables.sql` |
| `DIM_CREDIT_TIER` | Shared Dimensions | Internal credit risk tier classification | 15 | `CREDIT_TIER_SK` | `data_model/01_dim_tables.sql` |
| `DIM_GEOGRAPHY` | Shared Dimensions | State-level geographic reference with regulatory attributes | 16 | `GEOGRAPHY_SK` | `data_model/01_dim_tables.sql` |
| `DIM_EMPLOYEE` | Shared Dimensions | Employee master for collectors, underwriters, and managers (SCD Type 2) | 17 | `EMPLOYEE_SK` | `data_model/01_dim_tables.sql` |
| `DIM_LOAN_STATUS` | Shared Dimensions | Loan account status code reference | 15 | `LOAN_STATUS_SK` | `data_model/01_dim_tables.sql` |
| `DIM_PAYMENT_METHOD` | Shared Dimensions | Payment method reference | 11 | `PAYMENT_METHOD_SK` | `data_model/01_dim_tables.sql` |
| `FACT_LOAN_APPLICATION` | Origination | One row per credit application submitted | 46 | `LOAN_APPLICATION_SK` | `data_model/02_fact_origination.sql` |
| `FACT_CREDIT_DECISION` | Origination | One row per decision event per application | 34 | `CREDIT_DECISION_SK` | `data_model/02_fact_origination.sql` |
| `FACT_CREDIT_BUREAU_INQUIRY` | Origination | One row per credit bureau pull per application/customer | 28 | `INQUIRY_SK` | `data_model/02_fact_origination.sql` |
| `FACT_DEALER_RESERVE` | Origination | One row per dealer reserve record per funded application | 17 | `DEALER_RESERVE_SK` | `data_model/02_fact_origination.sql` |
| `FACT_LOAN_ACCOUNT` | Loan Servicing | One row per funded loan; central account hub | 58 | `LOAN_ACCOUNT_SK` | `data_model/03_fact_loan_servicing.sql` |
| `FACT_LOAN_BALANCE` | Loan Servicing | One row per loan per month-end snapshot | 28 | `LOAN_BALANCE_SK` | `data_model/03_fact_loan_servicing.sql` |
| `FACT_ACCOUNT_STATUS_HISTORY` | Loan Servicing | One row per account status change | 16 | `STATUS_HISTORY_SK` | `data_model/03_fact_loan_servicing.sql` |
| `FACT_RATE_CHANGE` | Loan Servicing | One row per interest-rate change | 14 | `RATE_CHANGE_SK` | `data_model/03_fact_loan_servicing.sql` |
| `FACT_TITLE_LIEN` | Loan Servicing | One row per title/lien record | 16 | `TITLE_LIEN_SK` | `data_model/03_fact_loan_servicing.sql` |
| `FACT_PAYMENT` | Payments | One row per payment posting event | 29 | `PAYMENT_SK` | `data_model/04_fact_payments.sql` |
| `FACT_PAYMENT_REVERSAL` | Payments | One row per payment reversal event | 17 | `PAYMENT_REVERSAL_SK` | `data_model/04_fact_payments.sql` |
| `FACT_FEE_ASSESSMENT` | Payments | One row per fee assessment | 15 | `FEE_ASSESSMENT_SK` | `data_model/04_fact_payments.sql` |
| `FACT_AUTOPAY_ENROLLMENT` | Payments | One row per autopay enrollment history record | 18 | `AUTOPAY_SK` | `data_model/04_fact_payments.sql` |
| `FACT_PAYOFF_QUOTE` | Payments | One row per payoff quote | 16 | `PAYOFF_QUOTE_SK` | `data_model/04_fact_payments.sql` |
| `DIM_COLLECTION_QUEUE` | Delinquency And Collections | Collection queue definitions (placed here with its domain) | 11 | `COLLECTION_QUEUE_SK` | `data_model/05_fact_delinquency_collections.sql` |
| `FACT_DELINQUENCY` | Delinquency And Collections | One row per loan per delinquency snapshot date | 25 | `DELINQUENCY_SK` | `data_model/05_fact_delinquency_collections.sql` |
| `FACT_COLLECTION_ACTIVITY` | Delinquency And Collections | One row per collection contact or action | 22 | `COLLECTION_ACTIVITY_SK` | `data_model/05_fact_delinquency_collections.sql` |
| `FACT_PROMISE_TO_PAY` | Delinquency And Collections | One row per promise-to-pay arrangement | 23 | `PROMISE_TO_PAY_SK` | `data_model/05_fact_delinquency_collections.sql` |
| `FACT_LOSS_MITIGATION` | Delinquency And Collections | One row per loss mitigation arrangement | 25 | `LOSS_MITIGATION_SK` | `data_model/05_fact_delinquency_collections.sql` |
| `FACT_SKIP_TRACE` | Delinquency And Collections | One row per skip trace action | 15 | `SKIP_TRACE_SK` | `data_model/05_fact_delinquency_collections.sql` |
| `FACT_CHARGE_OFF` | Charge-Off And Recovery | One row per charged-off loan | 29 | `CHARGE_OFF_SK` | `data_model/06_fact_charge_off_recovery.sql` |
| `FACT_RECOVERY` | Charge-Off And Recovery | One row per post-charge-off recovery transaction | 20 | `RECOVERY_SK` | `data_model/06_fact_charge_off_recovery.sql` |
| `FACT_RECOVERY_EXPENSE` | Charge-Off And Recovery | One row per recovery expense | 13 | `RECOVERY_EXPENSE_SK` | `data_model/06_fact_charge_off_recovery.sql` |
| `FACT_PORTFOLIO_SALE` | Charge-Off And Recovery | One row per charged-off debt sale record | 13 | `PORTFOLIO_SALE_SK` | `data_model/06_fact_charge_off_recovery.sql` |
| `DIM_REPOSSESSION_STATUS` | Repossession | Repossession workflow status reference | 9 | `REPOSSESSION_STATUS_SK` | `data_model/07_fact_repossession.sql` |
| `DIM_AUCTION_COMPANY` | Repossession | Auction company / remarketing partner reference | 14 | `AUCTION_COMPANY_SK` | `data_model/07_fact_repossession.sql` |
| `FACT_REPOSSESSION` | Repossession | One row per repossession order | 35 | `REPOSSESSION_SK` | `data_model/07_fact_repossession.sql` |
| `FACT_REPO_EXPENSE` | Repossession | One row per repossession expense | 12 | `REPO_EXPENSE_SK` | `data_model/07_fact_repossession.sql` |
| `FACT_VEHICLE_AUCTION` | Repossession | One row per vehicle auction/sale | 29 | `VEHICLE_AUCTION_SK` | `data_model/07_fact_repossession.sql` |
| `DIM_BANKRUPTCY_CHAPTER` | Bankruptcy | Chapter type reference (7, 11, 12, 13) | 10 | `BANKRUPTCY_CHAPTER_SK` | `data_model/08_fact_bankruptcy.sql` |
| `FACT_BANKRUPTCY` | Bankruptcy | One row per bankruptcy filing associated with a loan | 39 | `BANKRUPTCY_SK` | `data_model/08_fact_bankruptcy.sql` |
| `FACT_PROOF_OF_CLAIM` | Bankruptcy | One row per proof of claim per bankruptcy case | 23 | `PROOF_OF_CLAIM_SK` | `data_model/08_fact_bankruptcy.sql` |
| `FACT_REAFFIRMATION` | Bankruptcy | One row per reaffirmation agreement | 17 | `REAFFIRMATION_SK` | `data_model/08_fact_bankruptcy.sql` |
| `FACT_BK_TRUSTEE_PAYMENT` | Bankruptcy | One row per Chapter 13 trustee payment | 15 | `BK_TRUSTEE_PAYMENT_SK` | `data_model/08_fact_bankruptcy.sql` |
| `DIM_INSURANCE_TYPE` | Insurance | Insurance product type reference | 11 | `INSURANCE_TYPE_SK` | `data_model/09_fact_insurance.sql` |
| `FACT_INSURANCE_POLICY` | Insurance | One row per insurance policy associated with a loan | 28 | `INSURANCE_POLICY_SK` | `data_model/09_fact_insurance.sql` |
| `FACT_INSURANCE_CLAIM` | Insurance | One row per insurance claim event | 28 | `INSURANCE_CLAIM_SK` | `data_model/09_fact_insurance.sql` |
| `FACT_CPI_MONITORING` | Insurance | One row per CPI monitoring event | 18 | `CPI_MONITORING_SK` | `data_model/09_fact_insurance.sql` |
| `DIM_CREDIT_BUREAU` | Credit Bureau | Credit bureau reference (EFX, EXP, TU) | 10 | `CREDIT_BUREAU_SK` | `data_model/10_fact_credit_bureau.sql` |
| `FACT_CREDIT_BUREAU_RPT` | Credit Bureau | One row per loan per bureau per reporting cycle | 29 | `CREDIT_BUREAU_RPT_SK` | `data_model/10_fact_credit_bureau.sql` |
| `FACT_CREDIT_SCORE_HISTORY` | Credit Bureau | One row per customer score pull | 19 | `CREDIT_SCORE_HISTORY_SK` | `data_model/10_fact_credit_bureau.sql` |
| `FACT_DISPUTE_MANAGEMENT` | Credit Bureau | One row per consumer dispute | 19 | `DISPUTE_SK` | `data_model/10_fact_credit_bureau.sql` |
| `FACT_PORTFOLIO_SNAPSHOT` | Portfolio Performance | One row per month-end portfolio segment | 52 | `PORTFOLIO_SNAPSHOT_SK` | `data_model/11_fact_portfolio_performance.sql` |
| `FACT_VINTAGE_PERFORMANCE` | Portfolio Performance | One row per vintage, MOB, product/tier/channel segment | 30 | `VINTAGE_PERFORMANCE_SK` | `data_model/11_fact_portfolio_performance.sql` |
| `FACT_PREPAYMENT` | Portfolio Performance | One row per prepayment/payoff event | 21 | `PREPAYMENT_SK` | `data_model/11_fact_portfolio_performance.sql` |
| `FACT_LOSS_FORECAST` | Portfolio Performance | One row per forecast run, period, segment, and scenario | 24 | `LOSS_FORECAST_SK` | `data_model/11_fact_portfolio_performance.sql` |

## Relationship Summary

| From Table | Column | To Table | To Column | Constraint |
|---|---|---|---|---|
| `FACT_LOAN_APPLICATION` | `APPLICATION_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA_APP_DT` |
| `FACT_LOAN_APPLICATION` | `DEALER_SK` | `DIM_DEALER` | `DEALER_SK` | `FK_FLA_DEALER` |
| `FACT_LOAN_APPLICATION` | `BORROWER_CUST_SK` | `DIM_CUSTOMER` | `CUSTOMER_SK` | `FK_FLA_BORROWER` |
| `FACT_LOAN_APPLICATION` | `COBORROWER_CUST_SK` | `DIM_CUSTOMER` | `CUSTOMER_SK` | `FK_FLA_COBORROWER` |
| `FACT_LOAN_APPLICATION` | `VEHICLE_SK` | `DIM_VEHICLE` | `VEHICLE_SK` | `FK_FLA_VEHICLE` |
| `FACT_LOAN_APPLICATION` | `PRODUCT_SK` | `DIM_PRODUCT` | `PRODUCT_SK` | `FK_FLA_PRODUCT` |
| `FACT_LOAN_APPLICATION` | `CREDIT_TIER_SK` | `DIM_CREDIT_TIER` | `CREDIT_TIER_SK` | `FK_FLA_CREDIT_TIER` |
| `FACT_LOAN_APPLICATION` | `DECISION_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA_DECISION_DT` |
| `FACT_LOAN_APPLICATION` | `FUNDED_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA_FUNDED_DT` |
| `FACT_CREDIT_DECISION` | `LOAN_APPLICATION_SK` | `FACT_LOAN_APPLICATION` | `LOAN_APPLICATION_SK` | `FK_FCD_APP` |
| `FACT_CREDIT_DECISION` | `DECISION_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FCD_DT` |
| `FACT_CREDIT_DECISION` | `UNDERWRITER_EMPLOYEE_SK` | `DIM_EMPLOYEE` | `EMPLOYEE_SK` | `FK_FCD_UW` |
| `FACT_CREDIT_DECISION` | `CREDIT_TIER_SK` | `DIM_CREDIT_TIER` | `CREDIT_TIER_SK` | `FK_FCD_TIER` |
| `FACT_CREDIT_DECISION` | `ADVERSE_ACTION_SENT_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FCD_AA_DT` |
| `FACT_CREDIT_BUREAU_INQUIRY` | `LOAN_APPLICATION_SK` | `FACT_LOAN_APPLICATION` | `LOAN_APPLICATION_SK` | `FK_FCBI_APP` |
| `FACT_CREDIT_BUREAU_INQUIRY` | `CUSTOMER_SK` | `DIM_CUSTOMER` | `CUSTOMER_SK` | `FK_FCBI_CUST` |
| `FACT_CREDIT_BUREAU_INQUIRY` | `INQUIRY_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FCBI_DT` |
| `FACT_DEALER_RESERVE` | `LOAN_APPLICATION_SK` | `FACT_LOAN_APPLICATION` | `LOAN_APPLICATION_SK` | `FK_FDR_APP` |
| `FACT_DEALER_RESERVE` | `DEALER_SK` | `DIM_DEALER` | `DEALER_SK` | `FK_FDR_DEALER` |
| `FACT_DEALER_RESERVE` | `FUNDED_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FDR_DT` |
| `FACT_LOAN_ACCOUNT` | `LOAN_APPLICATION_SK` | `FACT_LOAN_APPLICATION` | `LOAN_APPLICATION_SK` | `FK_FLA2_APP` |
| `FACT_LOAN_ACCOUNT` | `BORROWER_CUST_SK` | `DIM_CUSTOMER` | `CUSTOMER_SK` | `FK_FLA2_BORROWER` |
| `FACT_LOAN_ACCOUNT` | `COBORROWER_CUST_SK` | `DIM_CUSTOMER` | `CUSTOMER_SK` | `FK_FLA2_COBORROWER` |
| `FACT_LOAN_ACCOUNT` | `VEHICLE_SK` | `DIM_VEHICLE` | `VEHICLE_SK` | `FK_FLA2_VEHICLE` |
| `FACT_LOAN_ACCOUNT` | `DEALER_SK` | `DIM_DEALER` | `DEALER_SK` | `FK_FLA2_DEALER` |
| `FACT_LOAN_ACCOUNT` | `PRODUCT_SK` | `DIM_PRODUCT` | `PRODUCT_SK` | `FK_FLA2_PRODUCT` |
| `FACT_LOAN_ACCOUNT` | `CREDIT_TIER_SK` | `DIM_CREDIT_TIER` | `CREDIT_TIER_SK` | `FK_FLA2_TIER` |
| `FACT_LOAN_ACCOUNT` | `CURRENT_LOAN_STATUS_SK` | `DIM_LOAN_STATUS` | `LOAN_STATUS_SK` | `FK_FLA2_STATUS` |
| `FACT_LOAN_ACCOUNT` | `FUNDING_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA2_FUND_DT` |
| `FACT_LOAN_ACCOUNT` | `FIRST_PMT_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA2_FPMT_DT` |
| `FACT_LOAN_ACCOUNT` | `MATURITY_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA2_MAT_DT` |
| `FACT_LOAN_ACCOUNT` | `CURRENT_MATURITY_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA2_CURMAT_DT` |
| `FACT_LOAN_ACCOUNT` | `PAYOFF_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA2_PAYOFF_DT` |
| `FACT_LOAN_ACCOUNT` | `CHARGE_OFF_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLA2_CO_DT` |
| `FACT_LOAN_BALANCE` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FLB_LOAN` |
| `FACT_LOAN_BALANCE` | `SNAPSHOT_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FLB_DT` |
| `FACT_LOAN_BALANCE` | `LOAN_STATUS_SK` | `DIM_LOAN_STATUS` | `LOAN_STATUS_SK` | `FK_FLB_STATUS` |
| `FACT_ACCOUNT_STATUS_HISTORY` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FASH_LOAN` |
| `FACT_ACCOUNT_STATUS_HISTORY` | `FROM_STATUS_SK` | `DIM_LOAN_STATUS` | `LOAN_STATUS_SK` | `FK_FASH_FROM_STATUS` |
| `FACT_ACCOUNT_STATUS_HISTORY` | `TO_STATUS_SK` | `DIM_LOAN_STATUS` | `LOAN_STATUS_SK` | `FK_FASH_TO_STATUS` |
| `FACT_ACCOUNT_STATUS_HISTORY` | `STATUS_CHANGE_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FASH_DT` |
| `FACT_ACCOUNT_STATUS_HISTORY` | `CHANGED_BY_EMPLOYEE_SK` | `DIM_EMPLOYEE` | `EMPLOYEE_SK` | `FK_FASH_EMP` |
| `FACT_PAYMENT` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FP_LOAN` |
| `FACT_PAYMENT` | `PAYMENT_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FP_PMT_DT` |
| `FACT_PAYMENT` | `EFFECTIVE_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FP_EFF_DT` |
| `FACT_PAYMENT` | `PAYMENT_METHOD_SK` | `DIM_PAYMENT_METHOD` | `PAYMENT_METHOD_SK` | `FK_FP_METHOD` |
| `FACT_PAYMENT` | `ENTERED_BY_EMPLOYEE_SK` | `DIM_EMPLOYEE` | `EMPLOYEE_SK` | `FK_FP_EMP` |
| `FACT_PAYMENT_REVERSAL` | `PAYMENT_SK` | `FACT_PAYMENT` | `PAYMENT_SK` | `FK_FPR_PMT` |
| `FACT_PAYMENT_REVERSAL` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FPR_LOAN` |
| `FACT_PAYMENT_REVERSAL` | `REVERSAL_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FPR_DT` |
| `FACT_DELINQUENCY` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FDQ_LOAN` |
| `FACT_DELINQUENCY` | `SNAPSHOT_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FDQ_DT` |
| `FACT_DELINQUENCY` | `LOAN_STATUS_SK` | `DIM_LOAN_STATUS` | `LOAN_STATUS_SK` | `FK_FDQ_STATUS` |
| `FACT_DELINQUENCY` | `COLLECTION_QUEUE_SK` | `DIM_COLLECTION_QUEUE` | `COLLECTION_QUEUE_SK` | `FK_FDQ_QUEUE` |
| `FACT_DELINQUENCY` | `ASSIGNED_COLLECTOR_SK` | `DIM_EMPLOYEE` | `EMPLOYEE_SK` | `FK_FDQ_COLLECTOR` |
| `FACT_COLLECTION_ACTIVITY` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FCA_LOAN` |
| `FACT_COLLECTION_ACTIVITY` | `ACTIVITY_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FCA_DT` |
| `FACT_COLLECTION_ACTIVITY` | `COLLECTOR_EMPLOYEE_SK` | `DIM_EMPLOYEE` | `EMPLOYEE_SK` | `FK_FCA_EMP` |
| `FACT_COLLECTION_ACTIVITY` | `COLLECTION_QUEUE_SK` | `DIM_COLLECTION_QUEUE` | `COLLECTION_QUEUE_SK` | `FK_FCA_QUEUE` |
| `FACT_CHARGE_OFF` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FCO_LOAN` |
| `FACT_CHARGE_OFF` | `CHARGE_OFF_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FCO_DT` |
| `FACT_CHARGE_OFF` | `CREDIT_TIER_SK` | `DIM_CREDIT_TIER` | `CREDIT_TIER_SK` | `FK_FCO_TIER` |
| `FACT_CHARGE_OFF` | `APPROVED_BY_EMPLOYEE_SK` | `DIM_EMPLOYEE` | `EMPLOYEE_SK` | `FK_FCO_EMP` |
| `FACT_RECOVERY` | `CHARGE_OFF_SK` | `FACT_CHARGE_OFF` | `CHARGE_OFF_SK` | `FK_FREC_CO` |
| `FACT_RECOVERY` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FREC_LOAN` |
| `FACT_RECOVERY` | `RECOVERY_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FREC_DT` |
| `FACT_REPOSSESSION` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FREP_LOAN` |
| `FACT_REPOSSESSION` | `VEHICLE_SK` | `DIM_VEHICLE` | `VEHICLE_SK` | `FK_FREP_VEH` |
| `FACT_REPOSSESSION` | `REPO_ORDER_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FREP_ORDER_DT` |
| `FACT_REPOSSESSION` | `REPO_STATUS_SK` | `DIM_REPOSSESSION_STATUS` | `REPOSSESSION_STATUS_SK` | `FK_FREP_STATUS` |
| `FACT_VEHICLE_AUCTION` | `REPOSSESSION_SK` | `FACT_REPOSSESSION` | `REPOSSESSION_SK` | `FK_FVA_REPO` |
| `FACT_VEHICLE_AUCTION` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FVA_LOAN` |
| `FACT_VEHICLE_AUCTION` | `VEHICLE_SK` | `DIM_VEHICLE` | `VEHICLE_SK` | `FK_FVA_VEH` |
| `FACT_VEHICLE_AUCTION` | `AUCTION_COMPANY_SK` | `DIM_AUCTION_COMPANY` | `AUCTION_COMPANY_SK` | `FK_FVA_AUCTION_CO` |
| `FACT_VEHICLE_AUCTION` | `SALE_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FVA_SALE_DT` |
| `FACT_BANKRUPTCY` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FBK_LOAN` |
| `FACT_BANKRUPTCY` | `CUSTOMER_SK` | `DIM_CUSTOMER` | `CUSTOMER_SK` | `FK_FBK_CUST` |
| `FACT_BANKRUPTCY` | `FILING_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FBK_FILING_DT` |
| `FACT_INSURANCE_POLICY` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FIP_LOAN` |
| `FACT_INSURANCE_POLICY` | `INSURANCE_TYPE_SK` | `DIM_INSURANCE_TYPE` | `INSURANCE_TYPE_SK` | `FK_FIP_TYPE` |
| `FACT_INSURANCE_POLICY` | `VEHICLE_SK` | `DIM_VEHICLE` | `VEHICLE_SK` | `FK_FIP_VEH` |
| `FACT_INSURANCE_POLICY` | `BORROWER_CUST_SK` | `DIM_CUSTOMER` | `CUSTOMER_SK` | `FK_FIP_CUST` |
| `FACT_INSURANCE_POLICY` | `DEALER_SK` | `DIM_DEALER` | `DEALER_SK` | `FK_FIP_DEALER` |
| `FACT_CREDIT_BUREAU_RPT` | `LOAN_ACCOUNT_SK` | `FACT_LOAN_ACCOUNT` | `LOAN_ACCOUNT_SK` | `FK_FCBR_LOAN` |
| `FACT_CREDIT_BUREAU_RPT` | `CREDIT_BUREAU_SK` | `DIM_CREDIT_BUREAU` | `CREDIT_BUREAU_SK` | `FK_FCBR_BUREAU` |
| `FACT_CREDIT_BUREAU_RPT` | `CUSTOMER_SK` | `DIM_CUSTOMER` | `CUSTOMER_SK` | `FK_FCBR_CUST` |
| `FACT_CREDIT_BUREAU_RPT` | `REPORT_CYCLE_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FCBR_CYCLE_DT` |
| `FACT_PORTFOLIO_SNAPSHOT` | `SNAPSHOT_DT_SK` | `DIM_DATE` | `DATE_SK` | `FK_FPS_DT` |
| `FACT_PORTFOLIO_SNAPSHOT` | `PRODUCT_SK` | `DIM_PRODUCT` | `PRODUCT_SK` | `FK_FPS_PRODUCT` |
| `FACT_PORTFOLIO_SNAPSHOT` | `CREDIT_TIER_SK` | `DIM_CREDIT_TIER` | `CREDIT_TIER_SK` | `FK_FPS_TIER` |

## Modeling Conventions

- Amount fields ending in `_AMT` are USD decimal amounts unless the column description says otherwise.
- Date surrogate keys ending in `_DT_SK` join to `DIM_DATE.DATE_SK` and use `YYYYMMDD` integer format.
- Surrogate keys ending in `_SK` are join keys and should not be used as business logic identifiers.
- SCD Type 2 dimensions such as `DIM_CUSTOMER`, `DIM_DEALER`, and `DIM_EMPLOYEE` use `EFF_DT`, `EXP_DT`, and `CURR_IND`.
- Computed columns are listed with `Computed` data type and the SQL expression in Attributes.
