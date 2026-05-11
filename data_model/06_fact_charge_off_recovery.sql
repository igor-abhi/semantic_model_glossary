-- ============================================================
-- Auto Finance Analytics - Charge-off & Recovery Fact Tables
-- SQL Server 2019+
-- Run after: 03_fact_loan_servicing.sql
-- Domain: Charge-off events, post-CO recovery, expenses,
--         portfolio debt sales
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- FACT_CHARGE_OFF
-- One row per charge-off event per loan
-- Standard trigger: 120 days past due
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_CHARGE_OFF]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_CHARGE_OFF];
GO
CREATE TABLE [dbo].[FACT_CHARGE_OFF] (
    [CHARGE_OFF_SK]              INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [CHARGE_OFF_DT_SK]           INT             NOT NULL,   -- FK -> DIM_DATE
    [CHARGE_OFF_TYPE_CD]         VARCHAR(20)     NULL,       -- First Party, Skip, Bankruptcy, Repossession, Fraud, Total Loss
    [CHARGE_OFF_REASON_CD]       VARCHAR(30)     NULL,       -- 120 DPD, BK Discharged, Skip, Fraud, Total Loss
    [PRINCIPAL_CHARGED_OFF_AMT]  DECIMAL(12,2)   NOT NULL,
    [INTEREST_CHARGED_OFF_AMT]   DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [FEES_CHARGED_OFF_AMT]       DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [TOTAL_CHARGED_OFF_AMT]      DECIMAL(12,2)   NOT NULL,   -- = Principal + Interest + Fees
    [ACCRUED_INTEREST_AT_CO_AMT] DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [VEHICLE_REPOSSESSED_IND]    CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FCO_REPO]  CHECK ([VEHICLE_REPOSSESSED_IND] IN ('Y','N')),
    [VEHICLE_VALUE_AT_CO_AMT]    DECIMAL(10,2)   NULL,       -- Estimated vehicle value at charge-off USD
    [DEFICIENCY_BALANCE_AMT]     DECIMAL(12,2)   NULL,       -- Balance - vehicle value
    [DAYS_PAST_DUE_AT_CO_NBR]    SMALLINT        NOT NULL,
    [MONTHS_ON_BOOK_AT_CO_NBR]   SMALLINT        NOT NULL,
    [ORIGINAL_LOAN_AMOUNT_AMT]   DECIMAL(12,2)   NOT NULL,   -- For severity calculation
    [CREDIT_TIER_SK]             INT             NULL,       -- FK -> DIM_CREDIT_TIER at origination
    [VINTAGE_MONTH_YYYYMM]       INT             NOT NULL,
    [STATE_CD]                   CHAR(2)         NULL,
    [BANKRUPTCY_PENDING_IND]     CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FCO_BK]    CHECK ([BANKRUPTCY_PENDING_IND]  IN ('Y','N')),
    [PRIOR_DEFERRALS_CNT]        SMALLINT        NOT NULL DEFAULT 0,
    [PRIOR_MODIFICATIONS_CNT]    SMALLINT        NOT NULL DEFAULT 0,
    [APPROVED_BY_EMPLOYEE_SK]    INT             NULL,       -- FK -> DIM_EMPLOYEE
    [CHARGED_OFF_TO_CD]          VARCHAR(20)     NULL,       -- Internal Recovery, Third Party Sale, Attorney
    [ACCOUNT_ASSIGNED_TO_NM]     NVARCHAR(100)   NULL,       -- Agency or attorney assigned
    [FICO_SCORE_AT_CO_NBR]       SMALLINT        NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_CHARGE_OFF] PRIMARY KEY CLUSTERED ([CHARGE_OFF_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FCO_LOAN_SK]       ON [dbo].[FACT_CHARGE_OFF] ([LOAN_ACCOUNT_SK]);  -- One CO per loan
CREATE NONCLUSTERED INDEX [IX_FCO_DT]                   ON [dbo].[FACT_CHARGE_OFF] ([CHARGE_OFF_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FCO_VINTAGE]              ON [dbo].[FACT_CHARGE_OFF] ([VINTAGE_MONTH_YYYYMM]);
CREATE NONCLUSTERED INDEX [IX_FCO_STATE]                ON [dbo].[FACT_CHARGE_OFF] ([STATE_CD], [CHARGE_OFF_DT_SK]);
GO

-- ============================================================
-- FACT_RECOVERY
-- Post-charge-off recovery transactions
-- Multiple rows per charge-off (recoveries trickle in over time)
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_RECOVERY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_RECOVERY];
GO
CREATE TABLE [dbo].[FACT_RECOVERY] (
    [RECOVERY_SK]                INT             NOT NULL IDENTITY(1,1),
    [CHARGE_OFF_SK]              INT             NOT NULL,   -- FK -> FACT_CHARGE_OFF
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [RECOVERY_DT_SK]             INT             NOT NULL,   -- FK -> DIM_DATE
    [RECOVERY_TYPE_CD]           VARCHAR(30)     NOT NULL,   -- Direct Payment, Repo Sale, Insurance, GAP, BK Trustee, Tax Intercept, Wage Garnishment
    [RECOVERY_CHANNEL_CD]        VARCHAR(20)     NULL,       -- Internal, First Party Agency, Third Party Agency, Attorney, Portfolio Sale
    [RECOVERY_AMOUNT_AMT]        DECIMAL(10,2)   NOT NULL,   -- Gross recovery USD
    [RECOVERY_EXPENSE_AMT]       DECIMAL(8,2)    NOT NULL DEFAULT 0, -- Direct expenses to collect USD
    [NET_RECOVERY_AMT]           AS ([RECOVERY_AMOUNT_AMT] - [RECOVERY_EXPENSE_AMT]) PERSISTED,
    [AGENCY_FEE_PCT]             DECIMAL(5,2)    NULL,       -- Agency contingency fee (%)
    [AGENCY_FEE_AMT]             DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [COLLECTOR_AGENCY_NM]        NVARCHAR(100)   NULL,
    [ASSIGNED_COLLECTOR_SK]      INT             NULL,       -- FK -> DIM_EMPLOYEE (if in-house)
    [MONTHS_SINCE_CHARGE_OFF_NBR] SMALLINT       NOT NULL,  -- Seasoning at time of recovery
    [CUMULATIVE_RECOVERY_AMT]    DECIMAL(12,2)   NULL,       -- Running total (updated by ETL)
    [RECOVERY_RATE_PCT]          DECIMAL(5,2)    NULL,       -- Cumulative recovery % of charge-off
    [PAYMENT_APPLIED_TO_CD]      VARCHAR(20)     NULL,       -- Principal, Interest, Fees, Expense
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_RECOVERY] PRIMARY KEY CLUSTERED ([RECOVERY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FREC_CO_SK]     ON [dbo].[FACT_RECOVERY] ([CHARGE_OFF_SK], [RECOVERY_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FREC_LOAN_SK]   ON [dbo].[FACT_RECOVERY] ([LOAN_ACCOUNT_SK]);
CREATE NONCLUSTERED INDEX [IX_FREC_DT]        ON [dbo].[FACT_RECOVERY] ([RECOVERY_DT_SK]);
GO

-- ============================================================
-- FACT_RECOVERY_EXPENSE
-- Itemized recovery costs (legal fees, repo, skip trace, etc.)
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_RECOVERY_EXPENSE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_RECOVERY_EXPENSE];
GO
CREATE TABLE [dbo].[FACT_RECOVERY_EXPENSE] (
    [RECOVERY_EXPENSE_SK]        INT             NOT NULL IDENTITY(1,1),
    [CHARGE_OFF_SK]              INT             NOT NULL,   -- FK -> FACT_CHARGE_OFF
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [EXPENSE_DT_SK]              INT             NOT NULL,   -- FK -> DIM_DATE
    [EXPENSE_TYPE_CD]            VARCHAR(30)     NOT NULL,   -- Attorney Fees, Court Costs, Repo Fee, Storage, Transport, Skip Trace
    [EXPENSE_AMOUNT_AMT]         DECIMAL(8,2)    NOT NULL,
    [VENDOR_NM]                  NVARCHAR(100)   NULL,
    [INVOICE_NBR]                VARCHAR(30)     NULL,
    [RECOVERABLE_IND]            CHAR(1)         NOT NULL DEFAULT 'Y' CONSTRAINT [CK_FRE_REC]  CHECK ([RECOVERABLE_IND] IN ('Y','N')),
    [RECOVERED_AMT]              DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_RECOVERY_EXPENSE] PRIMARY KEY CLUSTERED ([RECOVERY_EXPENSE_SK])
);
CREATE NONCLUSTERED INDEX [IX_FRE_CO_SK]   ON [dbo].[FACT_RECOVERY_EXPENSE] ([CHARGE_OFF_SK]);
GO

-- ============================================================
-- FACT_PORTFOLIO_SALE
-- Charged-off debt portfolio/bulk sale events
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_PORTFOLIO_SALE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_PORTFOLIO_SALE];
GO
CREATE TABLE [dbo].[FACT_PORTFOLIO_SALE] (
    [PORTFOLIO_SALE_SK]          INT             NOT NULL IDENTITY(1,1),
    [CHARGE_OFF_SK]              INT             NOT NULL,   -- FK -> FACT_CHARGE_OFF
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [SALE_DT_SK]                 INT             NOT NULL,   -- FK -> DIM_DATE
    [BUYER_NM]                   NVARCHAR(100)   NOT NULL,   -- Debt buyer name
    [SALE_POOL_ID]               VARCHAR(30)     NOT NULL,   -- Sale pool / tranche identifier
    [FACE_VALUE_AMT]             DECIMAL(12,2)   NOT NULL,   -- Face value of debt sold USD
    [SALE_PRICE_AMT]             DECIMAL(12,2)   NOT NULL,   -- Actual sale proceeds USD
    [SALE_RATE_PCT]              AS (CAST([SALE_PRICE_AMT] AS DECIMAL(12,4)) / NULLIF([FACE_VALUE_AMT],0) * 100) PERSISTED, -- Cents on dollar
    [MONTHS_SINCE_CHARGE_OFF_NBR] SMALLINT       NOT NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_PORTFOLIO_SALE] PRIMARY KEY CLUSTERED ([PORTFOLIO_SALE_SK])
);
CREATE NONCLUSTERED INDEX [IX_FPS_CO_SK]   ON [dbo].[FACT_PORTFOLIO_SALE] ([CHARGE_OFF_SK]);
CREATE NONCLUSTERED INDEX [IX_FPS_SALE_DT] ON [dbo].[FACT_PORTFOLIO_SALE] ([SALE_DT_SK]);
GO

PRINT 'Charge-off and Recovery fact tables created successfully.';
GO
