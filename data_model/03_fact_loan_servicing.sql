-- ============================================================
-- Auto Finance Analytics - Loan Servicing Fact Tables
-- SQL Server 2019+
-- Run after: 02_fact_origination.sql
-- Domain: Loan accounts, monthly balances, status history,
--         rate changes, title/lien management
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- FACT_LOAN_ACCOUNT
-- Central fact table - one row per funded loan
-- Hub of the entire data model
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_LOAN_ACCOUNT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_LOAN_ACCOUNT];
GO
CREATE TABLE [dbo].[FACT_LOAN_ACCOUNT] (
    [LOAN_ACCOUNT_SK]                INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_ID]                VARCHAR(30)     NOT NULL,   -- Source system account number
    [APPLICATION_ID]                 VARCHAR(30)     NULL,       -- Originating application ID
    [LOAN_APPLICATION_SK]            INT             NULL,       -- FK -> FACT_LOAN_APPLICATION
    [BORROWER_CUST_SK]               INT             NOT NULL,   -- FK -> DIM_CUSTOMER (primary)
    [COBORROWER_CUST_SK]             INT             NULL,       -- FK -> DIM_CUSTOMER (co-borrower)
    [VEHICLE_SK]                     INT             NOT NULL,   -- FK -> DIM_VEHICLE
    [DEALER_SK]                      INT             NOT NULL,   -- FK -> DIM_DEALER
    [PRODUCT_SK]                     INT             NOT NULL,   -- FK -> DIM_PRODUCT
    [CREDIT_TIER_SK]                 INT             NOT NULL,   -- FK -> DIM_CREDIT_TIER (at booking)
    [CURRENT_LOAN_STATUS_SK]         INT             NOT NULL,   -- FK -> DIM_LOAN_STATUS
    [STATE_CD]                       CHAR(2)         NULL,       -- Borrower state at origination
    [CHANNEL_CD]                     VARCHAR(20)     NULL,       -- Origination channel

    -- Key dates
    [FUNDING_DT_SK]                  INT             NOT NULL,   -- FK -> DIM_DATE: booking date
    [FIRST_PMT_DT_SK]                INT             NULL,       -- FK -> DIM_DATE: first payment due
    [MATURITY_DT_SK]                 INT             NULL,       -- FK -> DIM_DATE: original maturity
    [CURRENT_MATURITY_DT_SK]         INT             NULL,       -- FK -> DIM_DATE: current maturity (may extend with deferrals)
    [NEXT_PMT_DUE_DT_SK]             INT             NULL,       -- FK -> DIM_DATE: next payment due
    [LAST_PMT_DT_SK]                 INT             NULL,       -- FK -> DIM_DATE: last payment received
    [PAYOFF_DT_SK]                   INT             NULL,       -- FK -> DIM_DATE: paid-in-full date
    [CHARGE_OFF_DT_SK]               INT             NULL,       -- FK -> DIM_DATE: charge-off date

    -- Origination amounts
    [ORIGINAL_LOAN_AMOUNT_AMT]       DECIMAL(12,2)   NOT NULL,   -- Original principal USD
    [FUNDING_AMOUNT_AMT]             DECIMAL(12,2)   NULL,       -- Amount funded to dealer USD
    [ORIGINAL_INTEREST_RATE_PCT]     DECIMAL(7,4)    NOT NULL,   -- Contract interest rate (%)
    [APR_PCT]                        DECIMAL(7,4)    NULL,       -- Annual Percentage Rate Reg Z (%)
    [ORIGINAL_TERM_MONTHS_NBR]       SMALLINT        NOT NULL,   -- Original term in months
    [ORIGINAL_PAYMENT_AMT]           DECIMAL(10,2)   NOT NULL,   -- Original scheduled monthly payment USD

    -- Current state
    [CURRENT_INTEREST_RATE_PCT]      DECIMAL(7,4)    NOT NULL,   -- Current effective rate (may differ if modified)
    [CURRENT_PAYMENT_AMT]            DECIMAL(10,2)   NOT NULL,   -- Current scheduled payment USD
    [CURRENT_PRINCIPAL_BALANCE_AMT]  DECIMAL(12,2)   NOT NULL DEFAULT 0, -- Current principal balance USD
    [CURRENT_INTEREST_BALANCE_AMT]   DECIMAL(10,2)   NOT NULL DEFAULT 0, -- Accrued unpaid interest USD
    [CURRENT_FEES_BALANCE_AMT]       DECIMAL(10,2)   NOT NULL DEFAULT 0, -- Outstanding fees USD
    [CURRENT_TOTAL_BALANCE_AMT]      DECIMAL(12,2)   NOT NULL DEFAULT 0, -- Total amount owed USD
    [REMAINING_TERM_MONTHS_NBR]      SMALLINT        NULL,
    [DAYS_PAST_DUE_NBR]              SMALLINT        NOT NULL DEFAULT 0,
    [LAST_PMT_AMT]                   DECIMAL(10,2)   NULL,       -- Amount of most recent payment USD

    -- Vehicle / collateral
    [ORIGINAL_VEHICLE_VALUE_AMT]     DECIMAL(10,2)   NULL,       -- Vehicle value at origination USD
    [CURRENT_VEHICLE_VALUE_AMT]      DECIMAL(10,2)   NULL,       -- Estimated current value USD
    [ORIGINAL_LTV_PCT]               DECIMAL(5,2)    NULL,       -- LTV at origination (%)
    [CURRENT_LTV_PCT]                DECIMAL(5,2)    NULL,       -- Current LTV (%)

    -- Delinquency history counters
    [TIMES_30_DPD_NBR]               SMALLINT        NOT NULL DEFAULT 0,
    [TIMES_60_DPD_NBR]               SMALLINT        NOT NULL DEFAULT 0,
    [TIMES_90_DPD_NBR]               SMALLINT        NOT NULL DEFAULT 0,

    -- Loss mitigation history counters
    [DEFERRALS_GRANTED_CNT]          SMALLINT        NOT NULL DEFAULT 0,
    [MODIFICATIONS_CNT]              SMALLINT        NOT NULL DEFAULT 0,

    -- Cumulative payment history
    [TOTAL_PAYMENTS_RECEIVED_AMT]    DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [TOTAL_INTEREST_PAID_AMT]        DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [TOTAL_FEES_PAID_AMT]            DECIMAL(10,2)   NOT NULL DEFAULT 0,

    -- Digital engagement
    [AUTOPAY_IND]                    CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FLA_AUTOPAY]   CHECK ([AUTOPAY_IND]   IN ('Y','N')),
    [EBILLING_IND]                   CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FLA_EBILL]     CHECK ([EBILLING_IND]  IN ('Y','N')),
    [PAPERLESS_IND]                  CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FLA_PAPER]     CHECK ([PAPERLESS_IND] IN ('Y','N')),

    -- Portfolio / investor
    [SERVICER_CD]                    VARCHAR(20)     NULL,       -- In-house or sub-servicer code
    [PORTFOLIO_CD]                   VARCHAR(20)     NULL,       -- Portfolio or investor code
    [POOL_CD]                        VARCHAR(20)     NULL,       -- ABS securitization pool ID
    [VINTAGE_MONTH_YYYYMM]           INT             NOT NULL,   -- Funding month as YYYYMM integer

    [CREATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]               VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_LOAN_ACCOUNT] PRIMARY KEY CLUSTERED ([LOAN_ACCOUNT_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FLA_LOAN_ID]           ON [dbo].[FACT_LOAN_ACCOUNT] ([LOAN_ACCOUNT_ID]);
CREATE NONCLUSTERED INDEX [IX_FLA_BORROWER]                 ON [dbo].[FACT_LOAN_ACCOUNT] ([BORROWER_CUST_SK]);
CREATE NONCLUSTERED INDEX [IX_FLA_VEHICLE]                  ON [dbo].[FACT_LOAN_ACCOUNT] ([VEHICLE_SK]);
CREATE NONCLUSTERED INDEX [IX_FLA_DEALER_VINTAGE]           ON [dbo].[FACT_LOAN_ACCOUNT] ([DEALER_SK], [VINTAGE_MONTH_YYYYMM]);
CREATE NONCLUSTERED INDEX [IX_FLA_STATUS]                   ON [dbo].[FACT_LOAN_ACCOUNT] ([CURRENT_LOAN_STATUS_SK]);
CREATE NONCLUSTERED INDEX [IX_FLA_FUNDING_DT]               ON [dbo].[FACT_LOAN_ACCOUNT] ([FUNDING_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FLA_VINTAGE]                  ON [dbo].[FACT_LOAN_ACCOUNT] ([VINTAGE_MONTH_YYYYMM]);
CREATE NONCLUSTERED INDEX [IX_FLA_DPD]                      ON [dbo].[FACT_LOAN_ACCOUNT] ([DAYS_PAST_DUE_NBR]) INCLUDE ([LOAN_ACCOUNT_SK],[CURRENT_PRINCIPAL_BALANCE_AMT]);
GO

-- ============================================================
-- FACT_LOAN_BALANCE
-- Monthly balance snapshot - one row per loan per month-end
-- Use this for all historical portfolio balance reporting
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_LOAN_BALANCE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_LOAN_BALANCE];
GO
CREATE TABLE [dbo].[FACT_LOAN_BALANCE] (
    [LOAN_BALANCE_SK]            INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [SNAPSHOT_DT_SK]             INT             NOT NULL,   -- FK -> DIM_DATE (month-end date)
    [SNAPSHOT_MONTH_YYYYMM]      INT             NOT NULL,   -- Reporting month as YYYYMM
    [LOAN_STATUS_SK]             INT             NOT NULL,   -- FK -> DIM_LOAN_STATUS at snapshot
    [PRINCIPAL_BALANCE_AMT]      DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [INTEREST_BALANCE_AMT]       DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [FEES_BALANCE_AMT]           DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [TOTAL_BALANCE_AMT]          DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [SCHEDULED_PAYMENT_AMT]      DECIMAL(10,2)   NULL,
    [ACTUAL_PAYMENT_AMT]         DECIMAL(10,2)   NULL DEFAULT 0,   -- Payments received in this month
    [PRINCIPAL_PAID_AMT]         DECIMAL(10,2)   NULL DEFAULT 0,
    [INTEREST_PAID_AMT]          DECIMAL(10,2)   NULL DEFAULT 0,
    [FEES_PAID_AMT]              DECIMAL(10,2)   NULL DEFAULT 0,
    [DAYS_PAST_DUE_NBR]          SMALLINT        NOT NULL DEFAULT 0,
    [DPD_BUCKET_CD]              VARCHAR(10)     NULL,       -- Current, 1-29, 30-59, 60-89, 90-119, 120+, CO
    [INTEREST_RATE_PCT]          DECIMAL(7,4)    NULL,
    [VEHICLE_VALUE_AMT]          DECIMAL(10,2)   NULL,
    [LTV_PCT]                    DECIMAL(5,2)    NULL,
    [MONTHS_ON_BOOK_NBR]         SMALLINT        NOT NULL,   -- MOB = months since FUNDING_DT
    [REMAINING_TERM_MONTHS_NBR]  SMALLINT        NULL,
    [CHARGE_OFF_AMT]             DECIMAL(12,2)   NOT NULL DEFAULT 0, -- Charge-off in this month
    [RECOVERY_AMT]               DECIMAL(10,2)   NOT NULL DEFAULT 0, -- Recovery in this month
    [MODIFICATION_IND]           CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FLB_MOD]  CHECK ([MODIFICATION_IND] IN ('Y','N')),
    [DEFERRAL_IND]               CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FLB_DEF]  CHECK ([DEFERRAL_IND]     IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_LOAN_BALANCE] PRIMARY KEY CLUSTERED ([LOAN_BALANCE_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FLB_LOAN_MONTH]    ON [dbo].[FACT_LOAN_BALANCE] ([LOAN_ACCOUNT_SK], [SNAPSHOT_MONTH_YYYYMM]);
CREATE NONCLUSTERED INDEX [IX_FLB_SNAPSHOT_DT]          ON [dbo].[FACT_LOAN_BALANCE] ([SNAPSHOT_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FLB_MONTH_YYYYMM]         ON [dbo].[FACT_LOAN_BALANCE] ([SNAPSHOT_MONTH_YYYYMM]) INCLUDE ([LOAN_ACCOUNT_SK],[PRINCIPAL_BALANCE_AMT],[DPD_BUCKET_CD]);
GO

-- ============================================================
-- FACT_ACCOUNT_STATUS_HISTORY
-- Status transition audit log - one row per status change
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_ACCOUNT_STATUS_HISTORY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_ACCOUNT_STATUS_HISTORY];
GO
CREATE TABLE [dbo].[FACT_ACCOUNT_STATUS_HISTORY] (
    [STATUS_HISTORY_SK]          INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [STATUS_SEQUENCE_NBR]        SMALLINT        NOT NULL,   -- Sequence number of this change
    [FROM_STATUS_SK]             INT             NULL,       -- FK -> DIM_LOAN_STATUS (prior status)
    [TO_STATUS_SK]               INT             NOT NULL,   -- FK -> DIM_LOAN_STATUS (new status)
    [STATUS_CHANGE_DT_SK]        INT             NOT NULL,   -- FK -> DIM_DATE
    [STATUS_CHANGE_REASON_CD]    VARCHAR(30)     NULL,
    [EFFECTIVE_DT]               DATE            NOT NULL,
    [END_DT]                     DATE            NULL,       -- NULL = still current status
    [DAYS_IN_STATUS_NBR]         INT             NULL,       -- Populated when status ends
    [CHANGED_BY_EMPLOYEE_SK]     INT             NULL,       -- FK -> DIM_EMPLOYEE; NULL if system
    [SYSTEM_GENERATED_IND]       CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FASH_SYS] CHECK ([SYSTEM_GENERATED_IND] IN ('Y','N')),
    [NOTES_TXT]                  NVARCHAR(1000)  NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_ACCOUNT_STATUS_HISTORY] PRIMARY KEY CLUSTERED ([STATUS_HISTORY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FASH_LOAN_SK]  ON [dbo].[FACT_ACCOUNT_STATUS_HISTORY] ([LOAN_ACCOUNT_SK], [STATUS_SEQUENCE_NBR]);
CREATE NONCLUSTERED INDEX [IX_FASH_DT]       ON [dbo].[FACT_ACCOUNT_STATUS_HISTORY] ([STATUS_CHANGE_DT_SK]);
GO

-- ============================================================
-- FACT_RATE_CHANGE
-- Interest rate modification history
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_RATE_CHANGE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_RATE_CHANGE];
GO
CREATE TABLE [dbo].[FACT_RATE_CHANGE] (
    [RATE_CHANGE_SK]             INT            NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT            NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [CHANGE_SEQUENCE_NBR]        SMALLINT       NOT NULL,
    [CHANGE_DT_SK]               INT            NOT NULL,   -- FK -> DIM_DATE
    [CHANGE_REASON_CD]           VARCHAR(30)    NULL,       -- SCRA Rate Cap, Loss Mitigation, Error Correction
    [PRIOR_RATE_PCT]             DECIMAL(7,4)   NOT NULL,
    [NEW_RATE_PCT]               DECIMAL(7,4)   NOT NULL,
    [EFFECTIVE_DT]               DATE           NOT NULL,
    [PRIOR_PAYMENT_AMT]          DECIMAL(10,2)  NULL,
    [NEW_PAYMENT_AMT]            DECIMAL(10,2)  NULL,
    [APPROVED_BY_EMPLOYEE_SK]    INT            NULL,       -- FK -> DIM_EMPLOYEE
    [CREATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)    NOT NULL,
    CONSTRAINT [PK_FACT_RATE_CHANGE] PRIMARY KEY CLUSTERED ([RATE_CHANGE_SK])
);
CREATE NONCLUSTERED INDEX [IX_FRC_LOAN_SK] ON [dbo].[FACT_RATE_CHANGE] ([LOAN_ACCOUNT_SK]);
GO

-- ============================================================
-- FACT_TITLE_LIEN
-- Vehicle title and lien perfection tracking
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_TITLE_LIEN]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_TITLE_LIEN];
GO
CREATE TABLE [dbo].[FACT_TITLE_LIEN] (
    [TITLE_LIEN_SK]              INT            NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT            NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [VEHICLE_SK]                 INT            NOT NULL,   -- FK -> DIM_VEHICLE
    [STATE_CD]                   CHAR(2)        NOT NULL,   -- State where title is issued
    [TITLE_NBR]                  VARCHAR(30)    NULL,       -- DMV title number
    [LIEN_POSITION_NBR]          SMALLINT       NOT NULL DEFAULT 1, -- 1=first lien
    [TITLE_REQUEST_DT_SK]        INT            NULL,       -- FK -> DIM_DATE
    [TITLE_RECEIVED_DT_SK]       INT            NULL,       -- FK -> DIM_DATE
    [LIEN_PERFECTED_DT_SK]       INT            NULL,       -- FK -> DIM_DATE
    [TITLE_STATUS_CD]            VARCHAR(20)    NULL,       -- Requested, Received, Perfected, Released
    [ELECTRONIC_TITLE_IND]       CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_FTL_ELT]   CHECK ([ELECTRONIC_TITLE_IND]   IN ('Y','N')),
    [LIEN_RELEASE_DT_SK]         INT            NULL,       -- FK -> DIM_DATE (at payoff)
    [TITLE_ISSUE_CD]             VARCHAR(20)    NULL,       -- Clean, Salvage, Rebuilt, Flood, Prior Taxi
    [CREATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)    NOT NULL,
    CONSTRAINT [PK_FACT_TITLE_LIEN] PRIMARY KEY CLUSTERED ([TITLE_LIEN_SK])
);
CREATE NONCLUSTERED INDEX [IX_FTL_LOAN_SK]  ON [dbo].[FACT_TITLE_LIEN] ([LOAN_ACCOUNT_SK]);
CREATE NONCLUSTERED INDEX [IX_FTL_VIN]      ON [dbo].[FACT_TITLE_LIEN] ([VEHICLE_SK]);
GO

PRINT 'Loan servicing fact tables created successfully.';
GO
