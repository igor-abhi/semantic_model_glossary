-- ============================================================
-- Auto Finance Analytics - Portfolio Performance Fact Tables
-- SQL Server 2019+
-- Run after: 01_dim_tables.sql
-- Domain: Monthly portfolio snapshots, vintage cohort analysis,
--         prepayment (CPR/SMM), CECL loss forecasting
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- FACT_PORTFOLIO_SNAPSHOT
-- Monthly aggregate snapshot per portfolio segment
-- Pre-aggregated for dashboard and investor reporting
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_PORTFOLIO_SNAPSHOT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_PORTFOLIO_SNAPSHOT];
GO
CREATE TABLE [dbo].[FACT_PORTFOLIO_SNAPSHOT] (
    [PORTFOLIO_SNAPSHOT_SK]          INT             NOT NULL IDENTITY(1,1),
    [SNAPSHOT_DT_SK]                 INT             NOT NULL,   -- FK -> DIM_DATE (month-end)
    [SNAPSHOT_MONTH_YYYYMM]          INT             NOT NULL,
    [PORTFOLIO_CD]                   VARCHAR(20)     NULL,       -- Portfolio or investor code
    [PRODUCT_SK]                     INT             NULL,       -- FK -> DIM_PRODUCT (NULL = all products)
    [CREDIT_TIER_SK]                 INT             NULL,       -- FK -> DIM_CREDIT_TIER (NULL = all tiers)
    [STATE_CD]                       CHAR(2)         NULL,       -- NULL = national total
    [CHANNEL_CD]                     VARCHAR(20)     NULL,
    [VEHICLE_CONDITION_CD]           VARCHAR(5)      NULL,       -- New, Used; NULL = combined
    -- Volume
    [ACTIVE_ACCOUNT_CNT]             INT             NOT NULL DEFAULT 0,
    [TOTAL_PRINCIPAL_BALANCE_AMT]    DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [TOTAL_BALANCE_AMT]              DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [AVERAGE_BALANCE_AMT]            DECIMAL(12,2)   NULL,
    [AVERAGE_ORIGINAL_BALANCE_AMT]   DECIMAL(12,2)   NULL,
    -- Rate / term averages
    [WEIGHTED_AVG_RATE_PCT]          DECIMAL(7,4)    NULL,
    [WEIGHTED_AVG_TERM_MONTHS_NBR]   DECIMAL(6,2)    NULL,
    [WEIGHTED_AVG_REMAINING_TERM_NBR] DECIMAL(6,2)   NULL,
    [WEIGHTED_AVG_LTV_PCT]           DECIMAL(5,2)    NULL,
    [WEIGHTED_AVG_PTI_PCT]           DECIMAL(5,2)    NULL,
    [WEIGHTED_AVG_FICO_NBR]          DECIMAL(5,1)    NULL,
    -- Monthly flow
    [NEW_ORIGINATIONS_CNT]           INT             NOT NULL DEFAULT 0,
    [NEW_ORIGINATIONS_AMT]           DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [PAYOFFS_CNT]                    INT             NOT NULL DEFAULT 0,
    [PAYOFFS_AMT]                    DECIMAL(18,2)   NOT NULL DEFAULT 0,
    -- Charge-off and recovery
    [CHARGE_OFFS_CNT]                INT             NOT NULL DEFAULT 0,
    [GROSS_CHARGE_OFF_AMT]           DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [RECOVERY_AMT]                   DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [NET_CHARGE_OFF_AMT]             AS ([GROSS_CHARGE_OFF_AMT] - [RECOVERY_AMT]) PERSISTED,
    [GROSS_LOSS_RATE_PCT]            DECIMAL(7,4)    NULL,       -- Annualized gross CO / avg balance
    [NET_LOSS_RATE_PCT]              DECIMAL(7,4)    NULL,       -- Annualized net CO / avg balance
    -- Delinquency
    [DELINQUENCY_30_CNT]             INT             NOT NULL DEFAULT 0,
    [DELINQUENCY_30_AMT]             DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [DELINQUENCY_60_CNT]             INT             NOT NULL DEFAULT 0,
    [DELINQUENCY_60_AMT]             DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [DELINQUENCY_90_CNT]             INT             NOT NULL DEFAULT 0,
    [DELINQUENCY_90_AMT]             DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [DELINQUENCY_30_RATE_PCT]        DECIMAL(7,4)    NULL,       -- 30+ DPD accounts / total accounts
    [DELINQUENCY_60_RATE_PCT]        DECIMAL(7,4)    NULL,
    [DELINQUENCY_90_RATE_PCT]        DECIMAL(7,4)    NULL,
    [DELINQUENCY_30_BAL_RATE_PCT]    DECIMAL(7,4)    NULL,       -- 30+ DPD balance / total balance
    -- Special status counts
    [BANKRUPTCY_ACTIVE_CNT]          INT             NOT NULL DEFAULT 0,
    [REPOSSESSION_ACTIVE_CNT]        INT             NOT NULL DEFAULT 0,
    [DEFERRAL_ACTIVE_CNT]            INT             NOT NULL DEFAULT 0,
    -- Prepayment
    [PREPAYMENT_CNT]                 INT             NOT NULL DEFAULT 0,
    [PREPAYMENT_AMT]                 DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [SCHEDULED_PRINCIPAL_AMT]        DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [ACTUAL_PRINCIPAL_AMT]           DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [CPR_PCT]                        DECIMAL(7,4)    NULL,       -- Conditional Prepayment Rate (annualized)
    [SMM_PCT]                        DECIMAL(7,4)    NULL,       -- Single Monthly Mortality
    [CREATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]               VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_PORTFOLIO_SNAPSHOT] PRIMARY KEY CLUSTERED ([PORTFOLIO_SNAPSHOT_SK])
);
CREATE NONCLUSTERED INDEX [IX_FPS_MONTH_TIER]   ON [dbo].[FACT_PORTFOLIO_SNAPSHOT] ([SNAPSHOT_MONTH_YYYYMM], [CREDIT_TIER_SK]);
CREATE NONCLUSTERED INDEX [IX_FPS_MONTH_STATE]  ON [dbo].[FACT_PORTFOLIO_SNAPSHOT] ([SNAPSHOT_MONTH_YYYYMM], [STATE_CD]);
GO

-- ============================================================
-- FACT_VINTAGE_PERFORMANCE
-- Vintage cohort performance curves
-- One row per vintage per months-on-book observation
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_VINTAGE_PERFORMANCE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_VINTAGE_PERFORMANCE];
GO
CREATE TABLE [dbo].[FACT_VINTAGE_PERFORMANCE] (
    [VINTAGE_PERFORMANCE_SK]             INT             NOT NULL IDENTITY(1,1),
    [VINTAGE_MONTH_YYYYMM]               INT             NOT NULL,   -- Funding cohort month
    [PERFORMANCE_MONTH_YYYYMM]           INT             NOT NULL,   -- Observation month
    [MONTHS_SEASONED_NBR]                SMALLINT        NOT NULL,   -- MOB = obs month - vintage month
    [PRODUCT_SK]                         INT             NULL,       -- FK -> DIM_PRODUCT
    [CREDIT_TIER_SK]                     INT             NULL,       -- FK -> DIM_CREDIT_TIER
    [CHANNEL_CD]                         VARCHAR(20)     NULL,
    -- Cohort counts
    [ORIGINAL_ACCOUNT_CNT]               INT             NOT NULL DEFAULT 0,
    [ORIGINAL_BALANCE_AMT]               DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [ACTIVE_ACCOUNT_CNT]                 INT             NOT NULL DEFAULT 0,
    [OUTSTANDING_BALANCE_AMT]            DECIMAL(18,2)   NOT NULL DEFAULT 0,
    -- Cumulative performance
    [CUMULATIVE_CHARGE_OFF_CNT]          INT             NOT NULL DEFAULT 0,
    [CUMULATIVE_GROSS_LOSS_AMT]          DECIMAL(18,2)   NOT NULL DEFAULT 0,
    [CUMULATIVE_RECOVERY_AMT]            DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [CUMULATIVE_NET_LOSS_AMT]            AS ([CUMULATIVE_GROSS_LOSS_AMT] - [CUMULATIVE_RECOVERY_AMT]) PERSISTED,
    [CUMULATIVE_GROSS_LOSS_RATE_PCT]     DECIMAL(7,4)    NULL,       -- Cumul gross loss / original balance
    [CUMULATIVE_NET_LOSS_RATE_PCT]       DECIMAL(7,4)    NULL,
    -- Period performance
    [PERIOD_CHARGE_OFF_CNT]              INT             NOT NULL DEFAULT 0,
    [PERIOD_GROSS_LOSS_AMT]              DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [PERIOD_NET_LOSS_AMT]                DECIMAL(12,2)   NOT NULL DEFAULT 0,
    -- Delinquency at this MOB
    [DELINQUENCY_30_RATE_PCT]            DECIMAL(7,4)    NULL,
    [DELINQUENCY_60_RATE_PCT]            DECIMAL(7,4)    NULL,
    [DELINQUENCY_90_RATE_PCT]            DECIMAL(7,4)    NULL,
    -- Prepayment at this MOB
    [CUMULATIVE_PREPAYMENT_RATE_PCT]     DECIMAL(7,4)    NULL,
    [PERIOD_CPR_PCT]                     DECIMAL(7,4)    NULL,
    -- Credit quality at this MOB
    [WEIGHTED_AVG_FICO_NBR]              DECIMAL(5,1)    NULL,
    [WEIGHTED_AVG_LTV_PCT]               DECIMAL(5,2)    NULL,
    [CREATE_TS]                          DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                          DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]                   VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_VINTAGE_PERFORMANCE] PRIMARY KEY CLUSTERED ([VINTAGE_PERFORMANCE_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FVP_VINTAGE_MOB_TIER] ON [dbo].[FACT_VINTAGE_PERFORMANCE]
    ([VINTAGE_MONTH_YYYYMM], [MONTHS_SEASONED_NBR], [CREDIT_TIER_SK], [CHANNEL_CD]);
CREATE NONCLUSTERED INDEX [IX_FVP_VINTAGE]              ON [dbo].[FACT_VINTAGE_PERFORMANCE] ([VINTAGE_MONTH_YYYYMM], [MONTHS_SEASONED_NBR]);
GO

-- ============================================================
-- FACT_PREPAYMENT
-- Individual prepayment and payoff events
-- Used to compute CPR/SMM at account level
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_PREPAYMENT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_PREPAYMENT];
GO
CREATE TABLE [dbo].[FACT_PREPAYMENT] (
    [PREPAYMENT_SK]              INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [PREPAYMENT_DT_SK]           INT             NOT NULL,   -- FK -> DIM_DATE
    [PREPAYMENT_TYPE_CD]         VARCHAR(20)     NULL,       -- Full Payoff, Curtailment, Refinance Payoff, Insurance
    [PREPAYMENT_REASON_CD]       VARCHAR(30)     NULL,       -- Sale of Vehicle, Refinance, Cash, Insurance Payoff, Total Loss
    [MONTHS_ON_BOOK_NBR]         SMALLINT        NOT NULL,
    [ORIGINAL_TERM_MONTHS_NBR]   SMALLINT        NOT NULL,
    [REMAINING_TERM_MONTHS_NBR]  SMALLINT        NOT NULL,
    [ORIGINAL_BALANCE_AMT]       DECIMAL(12,2)   NOT NULL,
    [PAYOFF_BALANCE_AMT]         DECIMAL(12,2)   NOT NULL,
    [PREPAYMENT_AMOUNT_AMT]      DECIMAL(12,2)   NOT NULL,
    [SCHEDULED_PRINCIPAL_AMT]    DECIMAL(10,2)   NULL,
    [UNSCHEDULED_PRINCIPAL_AMT]  DECIMAL(10,2)   NULL,
    [SMM_PCT]                    DECIMAL(7,4)    NULL,       -- Single Monthly Mortality for this account
    [CREDIT_TIER_SK]             INT             NULL,       -- FK -> DIM_CREDIT_TIER
    [VINTAGE_MONTH_YYYYMM]       INT             NOT NULL,
    [CHANNEL_CD]                 VARCHAR(20)     NULL,
    [NEW_LENDER_NM]              NVARCHAR(100)   NULL,       -- Refinancing lender (if known)
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_PREPAYMENT] PRIMARY KEY CLUSTERED ([PREPAYMENT_SK])
);
CREATE NONCLUSTERED INDEX [IX_FPREP_LOAN_SK]   ON [dbo].[FACT_PREPAYMENT] ([LOAN_ACCOUNT_SK]);
CREATE NONCLUSTERED INDEX [IX_FPREP_DT_TIER]   ON [dbo].[FACT_PREPAYMENT] ([PREPAYMENT_DT_SK], [CREDIT_TIER_SK]);
GO

-- ============================================================
-- FACT_LOSS_FORECAST
-- CECL / IFRS 9 expected credit loss projections
-- Scenario-based forward-looking loss estimates
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_LOSS_FORECAST]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_LOSS_FORECAST];
GO
CREATE TABLE [dbo].[FACT_LOSS_FORECAST] (
    [LOSS_FORECAST_SK]           INT             NOT NULL IDENTITY(1,1),
    [FORECAST_RUN_DT_SK]         INT             NOT NULL,   -- FK -> DIM_DATE: when model was run
    [FORECAST_VERSION_CD]        VARCHAR(20)     NOT NULL,   -- Version label for this forecast run
    [FORECAST_PERIOD_YYYYMM]     INT             NOT NULL,   -- Month being forecasted
    [PORTFOLIO_CD]               VARCHAR(20)     NULL,
    [PRODUCT_SK]                 INT             NULL,       -- FK -> DIM_PRODUCT
    [CREDIT_TIER_SK]             INT             NULL,       -- FK -> DIM_CREDIT_TIER
    [VINTAGE_MONTH_YYYYMM]       INT             NULL,       -- NULL = all vintages combined
    [MONTHS_SEASONED_NBR]        SMALLINT        NULL,       -- MOB at forecast period
    -- Forecast amounts
    [FORECAST_BALANCE_AMT]       DECIMAL(18,2)   NULL,
    [FORECAST_GROSS_LOSS_AMT]    DECIMAL(12,2)   NULL,
    [FORECAST_RECOVERY_AMT]      DECIMAL(10,2)   NULL,
    [FORECAST_NET_LOSS_AMT]      AS ([FORECAST_GROSS_LOSS_AMT] - [FORECAST_RECOVERY_AMT]) PERSISTED,
    [FORECAST_LOSS_RATE_PCT]     DECIMAL(7,4)    NULL,
    -- CECL components
    [PD_ESTIMATE_PCT]            DECIMAL(7,4)    NULL,       -- Probability of Default (%)
    [LGD_ESTIMATE_PCT]           DECIMAL(7,4)    NULL,       -- Loss Given Default (%)
    [EAD_AMT]                    DECIMAL(18,2)   NULL,       -- Exposure at Default USD
    [EXPECTED_CREDIT_LOSS_AMT]   AS (
                                    CAST([PD_ESTIMATE_PCT]/100.0 AS DECIMAL(18,6))
                                    * CAST([LGD_ESTIMATE_PCT]/100.0 AS DECIMAL(18,6))
                                    * [EAD_AMT]
                                 ) PERSISTED,               -- ECL = PD x LGD x EAD
    [MODEL_CD]                   VARCHAR(30)     NULL,
    [SCENARIO_CD]                VARCHAR(20)     NULL,       -- Base, Adverse, Severely Adverse
    [MACROECONOMIC_ASSUMPTIONS_TXT] NVARCHAR(1000) NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_LOSS_FORECAST] PRIMARY KEY CLUSTERED ([LOSS_FORECAST_SK])
);
CREATE NONCLUSTERED INDEX [IX_FLF_RUN_VERSION]  ON [dbo].[FACT_LOSS_FORECAST] ([FORECAST_RUN_DT_SK], [FORECAST_VERSION_CD]);
CREATE NONCLUSTERED INDEX [IX_FLF_PERIOD]       ON [dbo].[FACT_LOSS_FORECAST] ([FORECAST_PERIOD_YYYYMM], [SCENARIO_CD]);
GO

PRINT 'Portfolio Performance fact tables created successfully.';
GO
