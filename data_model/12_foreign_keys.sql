-- ============================================================
-- Auto Finance Analytics - Foreign Key Constraints
-- SQL Server 2019+
-- Run LAST after all table creation scripts (00 through 11)
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- DIM_EMPLOYEE (self-referencing)
-- ============================================================
ALTER TABLE [dbo].[DIM_EMPLOYEE]
    ADD CONSTRAINT [FK_DIM_EMP_SUPERVISOR]
    FOREIGN KEY ([SUPERVISOR_EMPLOYEE_SK]) REFERENCES [dbo].[DIM_EMPLOYEE] ([EMPLOYEE_SK]);
GO

-- ============================================================
-- FACT_LOAN_APPLICATION
-- ============================================================
ALTER TABLE [dbo].[FACT_LOAN_APPLICATION]
    ADD CONSTRAINT [FK_FLA_APP_DT]       FOREIGN KEY ([APPLICATION_DT_SK])  REFERENCES [dbo].[DIM_DATE]         ([DATE_SK]),
        CONSTRAINT [FK_FLA_DEALER]       FOREIGN KEY ([DEALER_SK])           REFERENCES [dbo].[DIM_DEALER]       ([DEALER_SK]),
        CONSTRAINT [FK_FLA_BORROWER]     FOREIGN KEY ([BORROWER_CUST_SK])    REFERENCES [dbo].[DIM_CUSTOMER]     ([CUSTOMER_SK]),
        CONSTRAINT [FK_FLA_COBORROWER]   FOREIGN KEY ([COBORROWER_CUST_SK])  REFERENCES [dbo].[DIM_CUSTOMER]     ([CUSTOMER_SK]),
        CONSTRAINT [FK_FLA_VEHICLE]      FOREIGN KEY ([VEHICLE_SK])          REFERENCES [dbo].[DIM_VEHICLE]      ([VEHICLE_SK]),
        CONSTRAINT [FK_FLA_PRODUCT]      FOREIGN KEY ([PRODUCT_SK])          REFERENCES [dbo].[DIM_PRODUCT]      ([PRODUCT_SK]),
        CONSTRAINT [FK_FLA_CREDIT_TIER]  FOREIGN KEY ([CREDIT_TIER_SK])      REFERENCES [dbo].[DIM_CREDIT_TIER]  ([CREDIT_TIER_SK]),
        CONSTRAINT [FK_FLA_DECISION_DT]  FOREIGN KEY ([DECISION_DT_SK])      REFERENCES [dbo].[DIM_DATE]         ([DATE_SK]),
        CONSTRAINT [FK_FLA_FUNDED_DT]    FOREIGN KEY ([FUNDED_DT_SK])        REFERENCES [dbo].[DIM_DATE]         ([DATE_SK]);
GO

-- ============================================================
-- FACT_CREDIT_DECISION
-- ============================================================
ALTER TABLE [dbo].[FACT_CREDIT_DECISION]
    ADD CONSTRAINT [FK_FCD_APP]          FOREIGN KEY ([LOAN_APPLICATION_SK])     REFERENCES [dbo].[FACT_LOAN_APPLICATION] ([LOAN_APPLICATION_SK]),
        CONSTRAINT [FK_FCD_DT]           FOREIGN KEY ([DECISION_DT_SK])          REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]),
        CONSTRAINT [FK_FCD_UW]           FOREIGN KEY ([UNDERWRITER_EMPLOYEE_SK]) REFERENCES [dbo].[DIM_EMPLOYEE]          ([EMPLOYEE_SK]),
        CONSTRAINT [FK_FCD_TIER]         FOREIGN KEY ([CREDIT_TIER_SK])          REFERENCES [dbo].[DIM_CREDIT_TIER]       ([CREDIT_TIER_SK]),
        CONSTRAINT [FK_FCD_AA_DT]        FOREIGN KEY ([ADVERSE_ACTION_SENT_DT_SK]) REFERENCES [dbo].[DIM_DATE]            ([DATE_SK]);
GO

-- ============================================================
-- FACT_CREDIT_BUREAU_INQUIRY
-- ============================================================
ALTER TABLE [dbo].[FACT_CREDIT_BUREAU_INQUIRY]
    ADD CONSTRAINT [FK_FCBI_APP]         FOREIGN KEY ([LOAN_APPLICATION_SK]) REFERENCES [dbo].[FACT_LOAN_APPLICATION] ([LOAN_APPLICATION_SK]),
        CONSTRAINT [FK_FCBI_CUST]        FOREIGN KEY ([CUSTOMER_SK])         REFERENCES [dbo].[DIM_CUSTOMER]          ([CUSTOMER_SK]),
        CONSTRAINT [FK_FCBI_DT]          FOREIGN KEY ([INQUIRY_DT_SK])       REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]);
GO

-- ============================================================
-- FACT_DEALER_RESERVE
-- ============================================================
ALTER TABLE [dbo].[FACT_DEALER_RESERVE]
    ADD CONSTRAINT [FK_FDR_APP]          FOREIGN KEY ([LOAN_APPLICATION_SK]) REFERENCES [dbo].[FACT_LOAN_APPLICATION] ([LOAN_APPLICATION_SK]),
        CONSTRAINT [FK_FDR_DEALER]       FOREIGN KEY ([DEALER_SK])           REFERENCES [dbo].[DIM_DEALER]            ([DEALER_SK]),
        CONSTRAINT [FK_FDR_DT]           FOREIGN KEY ([FUNDED_DT_SK])        REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]);
GO

-- ============================================================
-- FACT_LOAN_ACCOUNT
-- ============================================================
ALTER TABLE [dbo].[FACT_LOAN_ACCOUNT]
    ADD CONSTRAINT [FK_FLA2_APP]         FOREIGN KEY ([LOAN_APPLICATION_SK])     REFERENCES [dbo].[FACT_LOAN_APPLICATION] ([LOAN_APPLICATION_SK]),
        CONSTRAINT [FK_FLA2_BORROWER]    FOREIGN KEY ([BORROWER_CUST_SK])        REFERENCES [dbo].[DIM_CUSTOMER]          ([CUSTOMER_SK]),
        CONSTRAINT [FK_FLA2_COBORROWER]  FOREIGN KEY ([COBORROWER_CUST_SK])      REFERENCES [dbo].[DIM_CUSTOMER]          ([CUSTOMER_SK]),
        CONSTRAINT [FK_FLA2_VEHICLE]     FOREIGN KEY ([VEHICLE_SK])              REFERENCES [dbo].[DIM_VEHICLE]           ([VEHICLE_SK]),
        CONSTRAINT [FK_FLA2_DEALER]      FOREIGN KEY ([DEALER_SK])               REFERENCES [dbo].[DIM_DEALER]            ([DEALER_SK]),
        CONSTRAINT [FK_FLA2_PRODUCT]     FOREIGN KEY ([PRODUCT_SK])              REFERENCES [dbo].[DIM_PRODUCT]           ([PRODUCT_SK]),
        CONSTRAINT [FK_FLA2_TIER]        FOREIGN KEY ([CREDIT_TIER_SK])          REFERENCES [dbo].[DIM_CREDIT_TIER]       ([CREDIT_TIER_SK]),
        CONSTRAINT [FK_FLA2_STATUS]      FOREIGN KEY ([CURRENT_LOAN_STATUS_SK])  REFERENCES [dbo].[DIM_LOAN_STATUS]       ([LOAN_STATUS_SK]),
        CONSTRAINT [FK_FLA2_FUND_DT]     FOREIGN KEY ([FUNDING_DT_SK])           REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]),
        CONSTRAINT [FK_FLA2_FPMT_DT]     FOREIGN KEY ([FIRST_PMT_DT_SK])         REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]),
        CONSTRAINT [FK_FLA2_MAT_DT]      FOREIGN KEY ([MATURITY_DT_SK])          REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]),
        CONSTRAINT [FK_FLA2_CURMAT_DT]   FOREIGN KEY ([CURRENT_MATURITY_DT_SK])  REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]),
        CONSTRAINT [FK_FLA2_PAYOFF_DT]   FOREIGN KEY ([PAYOFF_DT_SK])            REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]),
        CONSTRAINT [FK_FLA2_CO_DT]       FOREIGN KEY ([CHARGE_OFF_DT_SK])        REFERENCES [dbo].[DIM_DATE]              ([DATE_SK]);
GO

-- ============================================================
-- FACT_LOAN_BALANCE
-- ============================================================
ALTER TABLE [dbo].[FACT_LOAN_BALANCE]
    ADD CONSTRAINT [FK_FLB_LOAN]         FOREIGN KEY ([LOAN_ACCOUNT_SK])  REFERENCES [dbo].[FACT_LOAN_ACCOUNT] ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FLB_DT]           FOREIGN KEY ([SNAPSHOT_DT_SK])   REFERENCES [dbo].[DIM_DATE]          ([DATE_SK]),
        CONSTRAINT [FK_FLB_STATUS]       FOREIGN KEY ([LOAN_STATUS_SK])   REFERENCES [dbo].[DIM_LOAN_STATUS]   ([LOAN_STATUS_SK]);
GO

-- ============================================================
-- FACT_ACCOUNT_STATUS_HISTORY
-- ============================================================
ALTER TABLE [dbo].[FACT_ACCOUNT_STATUS_HISTORY]
    ADD CONSTRAINT [FK_FASH_LOAN]        FOREIGN KEY ([LOAN_ACCOUNT_SK])         REFERENCES [dbo].[FACT_LOAN_ACCOUNT] ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FASH_FROM_STATUS] FOREIGN KEY ([FROM_STATUS_SK])          REFERENCES [dbo].[DIM_LOAN_STATUS]   ([LOAN_STATUS_SK]),
        CONSTRAINT [FK_FASH_TO_STATUS]   FOREIGN KEY ([TO_STATUS_SK])            REFERENCES [dbo].[DIM_LOAN_STATUS]   ([LOAN_STATUS_SK]),
        CONSTRAINT [FK_FASH_DT]          FOREIGN KEY ([STATUS_CHANGE_DT_SK])     REFERENCES [dbo].[DIM_DATE]          ([DATE_SK]),
        CONSTRAINT [FK_FASH_EMP]         FOREIGN KEY ([CHANGED_BY_EMPLOYEE_SK])  REFERENCES [dbo].[DIM_EMPLOYEE]      ([EMPLOYEE_SK]);
GO

-- ============================================================
-- FACT_PAYMENT
-- ============================================================
ALTER TABLE [dbo].[FACT_PAYMENT]
    ADD CONSTRAINT [FK_FP_LOAN]          FOREIGN KEY ([LOAN_ACCOUNT_SK])      REFERENCES [dbo].[FACT_LOAN_ACCOUNT]  ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FP_PMT_DT]        FOREIGN KEY ([PAYMENT_DT_SK])        REFERENCES [dbo].[DIM_DATE]           ([DATE_SK]),
        CONSTRAINT [FK_FP_EFF_DT]        FOREIGN KEY ([EFFECTIVE_DT_SK])      REFERENCES [dbo].[DIM_DATE]           ([DATE_SK]),
        CONSTRAINT [FK_FP_METHOD]        FOREIGN KEY ([PAYMENT_METHOD_SK])    REFERENCES [dbo].[DIM_PAYMENT_METHOD] ([PAYMENT_METHOD_SK]),
        CONSTRAINT [FK_FP_EMP]           FOREIGN KEY ([ENTERED_BY_EMPLOYEE_SK]) REFERENCES [dbo].[DIM_EMPLOYEE]     ([EMPLOYEE_SK]);
GO

-- ============================================================
-- FACT_PAYMENT_REVERSAL
-- ============================================================
ALTER TABLE [dbo].[FACT_PAYMENT_REVERSAL]
    ADD CONSTRAINT [FK_FPR_PMT]          FOREIGN KEY ([PAYMENT_SK])       REFERENCES [dbo].[FACT_PAYMENT]      ([PAYMENT_SK]),
        CONSTRAINT [FK_FPR_LOAN]         FOREIGN KEY ([LOAN_ACCOUNT_SK])  REFERENCES [dbo].[FACT_LOAN_ACCOUNT] ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FPR_DT]           FOREIGN KEY ([REVERSAL_DT_SK])   REFERENCES [dbo].[DIM_DATE]          ([DATE_SK]);
GO

-- ============================================================
-- FACT_DELINQUENCY
-- ============================================================
ALTER TABLE [dbo].[FACT_DELINQUENCY]
    ADD CONSTRAINT [FK_FDQ_LOAN]         FOREIGN KEY ([LOAN_ACCOUNT_SK])      REFERENCES [dbo].[FACT_LOAN_ACCOUNT]    ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FDQ_DT]           FOREIGN KEY ([SNAPSHOT_DT_SK])       REFERENCES [dbo].[DIM_DATE]             ([DATE_SK]),
        CONSTRAINT [FK_FDQ_STATUS]       FOREIGN KEY ([LOAN_STATUS_SK])       REFERENCES [dbo].[DIM_LOAN_STATUS]      ([LOAN_STATUS_SK]),
        CONSTRAINT [FK_FDQ_QUEUE]        FOREIGN KEY ([COLLECTION_QUEUE_SK])  REFERENCES [dbo].[DIM_COLLECTION_QUEUE] ([COLLECTION_QUEUE_SK]),
        CONSTRAINT [FK_FDQ_COLLECTOR]    FOREIGN KEY ([ASSIGNED_COLLECTOR_SK]) REFERENCES [dbo].[DIM_EMPLOYEE]        ([EMPLOYEE_SK]);
GO

-- ============================================================
-- FACT_COLLECTION_ACTIVITY
-- ============================================================
ALTER TABLE [dbo].[FACT_COLLECTION_ACTIVITY]
    ADD CONSTRAINT [FK_FCA_LOAN]         FOREIGN KEY ([LOAN_ACCOUNT_SK])     REFERENCES [dbo].[FACT_LOAN_ACCOUNT]    ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FCA_DT]           FOREIGN KEY ([ACTIVITY_DT_SK])      REFERENCES [dbo].[DIM_DATE]             ([DATE_SK]),
        CONSTRAINT [FK_FCA_EMP]          FOREIGN KEY ([COLLECTOR_EMPLOYEE_SK]) REFERENCES [dbo].[DIM_EMPLOYEE]       ([EMPLOYEE_SK]),
        CONSTRAINT [FK_FCA_QUEUE]        FOREIGN KEY ([COLLECTION_QUEUE_SK]) REFERENCES [dbo].[DIM_COLLECTION_QUEUE] ([COLLECTION_QUEUE_SK]);
GO

-- ============================================================
-- FACT_CHARGE_OFF
-- ============================================================
ALTER TABLE [dbo].[FACT_CHARGE_OFF]
    ADD CONSTRAINT [FK_FCO_LOAN]         FOREIGN KEY ([LOAN_ACCOUNT_SK])     REFERENCES [dbo].[FACT_LOAN_ACCOUNT] ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FCO_DT]           FOREIGN KEY ([CHARGE_OFF_DT_SK])    REFERENCES [dbo].[DIM_DATE]          ([DATE_SK]),
        CONSTRAINT [FK_FCO_TIER]         FOREIGN KEY ([CREDIT_TIER_SK])      REFERENCES [dbo].[DIM_CREDIT_TIER]   ([CREDIT_TIER_SK]),
        CONSTRAINT [FK_FCO_EMP]          FOREIGN KEY ([APPROVED_BY_EMPLOYEE_SK]) REFERENCES [dbo].[DIM_EMPLOYEE]  ([EMPLOYEE_SK]);
GO

-- ============================================================
-- FACT_RECOVERY
-- ============================================================
ALTER TABLE [dbo].[FACT_RECOVERY]
    ADD CONSTRAINT [FK_FREC_CO]          FOREIGN KEY ([CHARGE_OFF_SK])       REFERENCES [dbo].[FACT_CHARGE_OFF]   ([CHARGE_OFF_SK]),
        CONSTRAINT [FK_FREC_LOAN]        FOREIGN KEY ([LOAN_ACCOUNT_SK])     REFERENCES [dbo].[FACT_LOAN_ACCOUNT] ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FREC_DT]          FOREIGN KEY ([RECOVERY_DT_SK])      REFERENCES [dbo].[DIM_DATE]          ([DATE_SK]);
GO

-- ============================================================
-- FACT_REPOSSESSION
-- ============================================================
ALTER TABLE [dbo].[FACT_REPOSSESSION]
    ADD CONSTRAINT [FK_FREP_LOAN]        FOREIGN KEY ([LOAN_ACCOUNT_SK])     REFERENCES [dbo].[FACT_LOAN_ACCOUNT]      ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FREP_VEH]         FOREIGN KEY ([VEHICLE_SK])          REFERENCES [dbo].[DIM_VEHICLE]            ([VEHICLE_SK]),
        CONSTRAINT [FK_FREP_ORDER_DT]    FOREIGN KEY ([REPO_ORDER_DT_SK])    REFERENCES [dbo].[DIM_DATE]               ([DATE_SK]),
        CONSTRAINT [FK_FREP_STATUS]      FOREIGN KEY ([REPO_STATUS_SK])      REFERENCES [dbo].[DIM_REPOSSESSION_STATUS] ([REPOSSESSION_STATUS_SK]);
GO

-- ============================================================
-- FACT_VEHICLE_AUCTION
-- ============================================================
ALTER TABLE [dbo].[FACT_VEHICLE_AUCTION]
    ADD CONSTRAINT [FK_FVA_REPO]         FOREIGN KEY ([REPOSSESSION_SK])     REFERENCES [dbo].[FACT_REPOSSESSION]  ([REPOSSESSION_SK]),
        CONSTRAINT [FK_FVA_LOAN]         FOREIGN KEY ([LOAN_ACCOUNT_SK])     REFERENCES [dbo].[FACT_LOAN_ACCOUNT]  ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FVA_VEH]          FOREIGN KEY ([VEHICLE_SK])          REFERENCES [dbo].[DIM_VEHICLE]        ([VEHICLE_SK]),
        CONSTRAINT [FK_FVA_AUCTION_CO]   FOREIGN KEY ([AUCTION_COMPANY_SK])  REFERENCES [dbo].[DIM_AUCTION_COMPANY] ([AUCTION_COMPANY_SK]),
        CONSTRAINT [FK_FVA_SALE_DT]      FOREIGN KEY ([SALE_DT_SK])          REFERENCES [dbo].[DIM_DATE]           ([DATE_SK]);
GO

-- ============================================================
-- FACT_BANKRUPTCY
-- ============================================================
ALTER TABLE [dbo].[FACT_BANKRUPTCY]
    ADD CONSTRAINT [FK_FBK_LOAN]         FOREIGN KEY ([LOAN_ACCOUNT_SK])     REFERENCES [dbo].[FACT_LOAN_ACCOUNT]  ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FBK_CUST]         FOREIGN KEY ([CUSTOMER_SK])         REFERENCES [dbo].[DIM_CUSTOMER]       ([CUSTOMER_SK]),
        CONSTRAINT [FK_FBK_FILING_DT]    FOREIGN KEY ([FILING_DT_SK])        REFERENCES [dbo].[DIM_DATE]           ([DATE_SK]);
GO

-- ============================================================
-- FACT_INSURANCE_POLICY
-- ============================================================
ALTER TABLE [dbo].[FACT_INSURANCE_POLICY]
    ADD CONSTRAINT [FK_FIP_LOAN]         FOREIGN KEY ([LOAN_ACCOUNT_SK])     REFERENCES [dbo].[FACT_LOAN_ACCOUNT]  ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FIP_TYPE]         FOREIGN KEY ([INSURANCE_TYPE_SK])   REFERENCES [dbo].[DIM_INSURANCE_TYPE] ([INSURANCE_TYPE_SK]),
        CONSTRAINT [FK_FIP_VEH]          FOREIGN KEY ([VEHICLE_SK])          REFERENCES [dbo].[DIM_VEHICLE]        ([VEHICLE_SK]),
        CONSTRAINT [FK_FIP_CUST]         FOREIGN KEY ([BORROWER_CUST_SK])    REFERENCES [dbo].[DIM_CUSTOMER]       ([CUSTOMER_SK]),
        CONSTRAINT [FK_FIP_DEALER]       FOREIGN KEY ([DEALER_SK])           REFERENCES [dbo].[DIM_DEALER]         ([DEALER_SK]);
GO

-- ============================================================
-- FACT_CREDIT_BUREAU_RPT
-- ============================================================
ALTER TABLE [dbo].[FACT_CREDIT_BUREAU_RPT]
    ADD CONSTRAINT [FK_FCBR_LOAN]        FOREIGN KEY ([LOAN_ACCOUNT_SK])     REFERENCES [dbo].[FACT_LOAN_ACCOUNT] ([LOAN_ACCOUNT_SK]),
        CONSTRAINT [FK_FCBR_BUREAU]      FOREIGN KEY ([CREDIT_BUREAU_SK])    REFERENCES [dbo].[DIM_CREDIT_BUREAU]  ([CREDIT_BUREAU_SK]),
        CONSTRAINT [FK_FCBR_CUST]        FOREIGN KEY ([CUSTOMER_SK])         REFERENCES [dbo].[DIM_CUSTOMER]       ([CUSTOMER_SK]),
        CONSTRAINT [FK_FCBR_CYCLE_DT]    FOREIGN KEY ([REPORT_CYCLE_DT_SK])  REFERENCES [dbo].[DIM_DATE]           ([DATE_SK]);
GO

-- ============================================================
-- FACT_PORTFOLIO_SNAPSHOT
-- ============================================================
ALTER TABLE [dbo].[FACT_PORTFOLIO_SNAPSHOT]
    ADD CONSTRAINT [FK_FPS_DT]           FOREIGN KEY ([SNAPSHOT_DT_SK])      REFERENCES [dbo].[DIM_DATE]          ([DATE_SK]),
        CONSTRAINT [FK_FPS_PRODUCT]      FOREIGN KEY ([PRODUCT_SK])          REFERENCES [dbo].[DIM_PRODUCT]       ([PRODUCT_SK]),
        CONSTRAINT [FK_FPS_TIER]         FOREIGN KEY ([CREDIT_TIER_SK])      REFERENCES [dbo].[DIM_CREDIT_TIER]   ([CREDIT_TIER_SK]);
GO

PRINT 'All foreign key constraints created successfully.';
GO
