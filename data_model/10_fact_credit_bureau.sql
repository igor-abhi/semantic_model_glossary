-- ============================================================
-- Auto Finance Analytics - Credit Bureau Fact Tables
-- SQL Server 2019+
-- Run after: 03_fact_loan_servicing.sql
-- Domain: Metro 2 tradeline reporting, credit score history,
--         FCRA dispute management
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- DIM_CREDIT_BUREAU
-- Credit bureau reference (EFX, EXP, TU)
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_CREDIT_BUREAU]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_CREDIT_BUREAU];
GO
CREATE TABLE [dbo].[DIM_CREDIT_BUREAU] (
    [CREDIT_BUREAU_SK]       INT           NOT NULL IDENTITY(1,1),
    [BUREAU_CD]              VARCHAR(20)   NOT NULL,   -- EFX, EXP, TU
    [BUREAU_NM]              VARCHAR(30)   NOT NULL,
    [BUREAU_SHORT_NM]        VARCHAR(15)   NOT NULL,   -- Equifax, Experian, TransUnion
    [FURNISHER_ID]           VARCHAR(20)   NULL,       -- Lender's furnisher ID at this bureau
    [METRO_2_FORMAT_IND]     CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DCB_M2]     CHECK ([METRO_2_FORMAT_IND]  IN ('Y','N')),
    [REPORTING_FREQUENCY_CD] VARCHAR(15)   NULL,       -- Monthly, Semi-Monthly
    [ACTIVE_IND]             CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DCB_ACTIVE] CHECK ([ACTIVE_IND]          IN ('Y','N')),
    [CREATE_TS]              DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]              DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_CREDIT_BUREAU] PRIMARY KEY CLUSTERED ([CREDIT_BUREAU_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DCB_CD] ON [dbo].[DIM_CREDIT_BUREAU] ([BUREAU_CD]);
GO

-- ============================================================
-- FACT_CREDIT_BUREAU_RPT
-- Monthly tradeline reporting - one row per loan per bureau per cycle
-- Metro 2 format data; used for compliance audit and error detection
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_CREDIT_BUREAU_RPT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_CREDIT_BUREAU_RPT];
GO
CREATE TABLE [dbo].[FACT_CREDIT_BUREAU_RPT] (
    [CREDIT_BUREAU_RPT_SK]           INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]                INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [CREDIT_BUREAU_SK]               INT             NOT NULL,   -- FK -> DIM_CREDIT_BUREAU
    [REPORT_CYCLE_DT_SK]             INT             NOT NULL,   -- FK -> DIM_DATE: reporting cycle date
    [REPORT_CYCLE_YYYYMM]            INT             NOT NULL,   -- Reporting month YYYYMM
    [CUSTOMER_SK]                    INT             NOT NULL,   -- FK -> DIM_CUSTOMER
    -- Metro 2 Fields
    [ACCOUNT_TYPE_CD]                CHAR(2)         NULL,       -- Metro 2 account type (01=Auto loan)
    [ACCOUNT_STATUS_CD]              VARCHAR(5)      NULL,       -- Metro 2 account status code
    [PAYMENT_RATING_CD]              VARCHAR(5)      NULL,       -- Metro 2 payment rating (0,1,2,3,etc.)
    [PAYMENT_HISTORY_PROFILE]        CHAR(24)        NULL,       -- 24-month payment history string
    [SPECIAL_COMMENT_CD]             VARCHAR(5)      NULL,       -- Metro 2 special comment code
    [COMPLIANCE_CONDITION_CD]        VARCHAR(5)      NULL,       -- Metro 2 compliance condition
    -- Reported balances
    [CURRENT_BALANCE_AMT]            DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [AMOUNT_PAST_DUE_AMT]            DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [SCHEDULED_PAYMENT_AMT]          DECIMAL(10,2)   NULL,
    [ACTUAL_PAYMENT_AMT]             DECIMAL(10,2)   NULL,
    [ORIGINAL_CHARGE_OFF_AMT]        DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [DATE_OF_FIRST_DELINQUENCY_DT_SK] INT            NULL,       -- FK -> DIM_DATE: DOFD (critical for scoring)
    [DAYS_PAST_DUE_NBR]              SMALLINT        NOT NULL DEFAULT 0,
    [OPEN_CLOSED_IND]                CHAR(1)         NULL CONSTRAINT [CK_FCBR_OC] CHECK ([OPEN_CLOSED_IND] IN ('O','C')),
    [CONSUMER_INFO_INDICATOR_CD]     VARCHAR(5)      NULL,
    [ECOA_CD]                        CHAR(1)         NULL,       -- ECOA designator for this tradeline
    [FURNISHER_REFERENCE_NBR]        VARCHAR(30)     NULL,
    -- Submission tracking
    [REPORT_STATUS_CD]               VARCHAR(15)     NOT NULL,   -- Submitted, Accepted, Rejected, Resubmitted
    [REJECTION_REASON_CD]            VARCHAR(30)     NULL,
    [FILE_SUBMISSION_ID]             VARCHAR(50)     NULL,
    [CREATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]               VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_CREDIT_BUREAU_RPT] PRIMARY KEY CLUSTERED ([CREDIT_BUREAU_RPT_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FCBR_LOAN_BUR_MONTH] ON [dbo].[FACT_CREDIT_BUREAU_RPT] ([LOAN_ACCOUNT_SK], [CREDIT_BUREAU_SK], [REPORT_CYCLE_YYYYMM]);
CREATE NONCLUSTERED INDEX [IX_FCBR_CYCLE_DT]             ON [dbo].[FACT_CREDIT_BUREAU_RPT] ([REPORT_CYCLE_DT_SK]);
GO

-- ============================================================
-- FACT_CREDIT_SCORE_HISTORY
-- Customer credit score tracking over loan lifecycle
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_CREDIT_SCORE_HISTORY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_CREDIT_SCORE_HISTORY];
GO
CREATE TABLE [dbo].[FACT_CREDIT_SCORE_HISTORY] (
    [CREDIT_SCORE_HISTORY_SK]    INT             NOT NULL IDENTITY(1,1),
    [CUSTOMER_SK]                INT             NOT NULL,   -- FK -> DIM_CUSTOMER
    [LOAN_ACCOUNT_SK]            INT             NULL,       -- FK -> FACT_LOAN_ACCOUNT
    [SCORE_PULL_DT_SK]           INT             NOT NULL,   -- FK -> DIM_DATE
    [CREDIT_BUREAU_SK]           INT             NOT NULL,   -- FK -> DIM_CREDIT_BUREAU
    [FICO_SCORE_NBR]             SMALLINT        NULL,
    [FICO_MODEL_VERSION_CD]      VARCHAR(20)     NULL,       -- FICO 8, FICO Auto 8, FICO 9, VantageScore 4.0
    [VANTAGE_SCORE_NBR]          SMALLINT        NULL,
    [SCORE_REASON_1_CD]          VARCHAR(10)     NULL,
    [SCORE_REASON_2_CD]          VARCHAR(10)     NULL,
    [SCORE_REASON_3_CD]          VARCHAR(10)     NULL,
    [SCORE_REASON_4_CD]          VARCHAR(10)     NULL,
    [SCORE_PULL_REASON_CD]       VARCHAR(30)     NULL,       -- Origination, Annual Review, Collections Trigger, Portfolio Monitor
    [SCORE_CHANGE_NBR]           SMALLINT        NULL,       -- Point change from prior pull
    [CREDIT_TIER_SK]             INT             NULL,       -- FK -> DIM_CREDIT_TIER
    [MONTHS_ON_BOOK_AT_PULL_NBR] SMALLINT        NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_CREDIT_SCORE_HISTORY] PRIMARY KEY CLUSTERED ([CREDIT_SCORE_HISTORY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FCSH_CUST_DT]   ON [dbo].[FACT_CREDIT_SCORE_HISTORY] ([CUSTOMER_SK], [SCORE_PULL_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FCSH_LOAN_SK]   ON [dbo].[FACT_CREDIT_SCORE_HISTORY] ([LOAN_ACCOUNT_SK]);
GO

-- ============================================================
-- FACT_DISPUTE_MANAGEMENT
-- FCRA consumer dispute tracking
-- 30-day resolution SLA required by law
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_DISPUTE_MANAGEMENT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_DISPUTE_MANAGEMENT];
GO
CREATE TABLE [dbo].[FACT_DISPUTE_MANAGEMENT] (
    [DISPUTE_SK]                     INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]                INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [CUSTOMER_SK]                    INT             NOT NULL,   -- FK -> DIM_CUSTOMER
    [CREDIT_BUREAU_SK]               INT             NOT NULL,   -- FK -> DIM_CREDIT_BUREAU
    [DISPUTE_RECEIVED_DT_SK]         INT             NOT NULL,   -- FK -> DIM_DATE
    [DISPUTE_DUE_DT_SK]              INT             NOT NULL,   -- FK -> DIM_DATE: FCRA 30/45 day deadline
    [DISPUTE_RESOLVED_DT_SK]         INT             NULL,       -- FK -> DIM_DATE; NULL if open
    [DISPUTE_TYPE_CD]                VARCHAR(30)     NULL,       -- Balance Error, Status Error, Not Mine, Payment History, Personal Info
    [DISPUTE_CHANNEL_CD]             VARCHAR(20)     NULL,       -- Direct, ACDV, E-Oscar, Mail, Phone
    [DISPUTE_REASON_TXT]             NVARCHAR(1000)  NULL,
    [INVESTIGATION_RESULT_CD]        VARCHAR(20)     NULL,       -- Verified (no change), Updated, Deleted, Unresolvable
    [CORRECTION_MADE_IND]            CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FDM_CORR]  CHECK ([CORRECTION_MADE_IND]   IN ('Y','N')),
    [CORRECTION_DESC]                NVARCHAR(500)   NULL,
    [METRO_2_UPDATE_SENT_IND]        CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FDM_M2]    CHECK ([METRO_2_UPDATE_SENT_IND] IN ('Y','N')),
    [DAYS_TO_RESOLVE_NBR]            SMALLINT        NULL,       -- Computed: dispute resolved - received
    [ESCALATED_IND]                  CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FDM_ESC]   CHECK ([ESCALATED_IND]          IN ('Y','N')),
    [CREATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]               VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_DISPUTE_MANAGEMENT] PRIMARY KEY CLUSTERED ([DISPUTE_SK])
);
CREATE NONCLUSTERED INDEX [IX_FDM_LOAN_SK]    ON [dbo].[FACT_DISPUTE_MANAGEMENT] ([LOAN_ACCOUNT_SK]);
CREATE NONCLUSTERED INDEX [IX_FDM_RCV_DT]     ON [dbo].[FACT_DISPUTE_MANAGEMENT] ([DISPUTE_RECEIVED_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FDM_OPEN]        ON [dbo].[FACT_DISPUTE_MANAGEMENT] ([DISPUTE_DUE_DT_SK]) WHERE [DISPUTE_RESOLVED_DT_SK] IS NULL;
GO

PRINT 'Credit Bureau fact tables created successfully.';
GO
