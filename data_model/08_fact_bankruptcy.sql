-- ============================================================
-- Auto Finance Analytics - Bankruptcy Fact Tables
-- SQL Server 2019+
-- Run after: 03_fact_loan_servicing.sql
-- Domain: BK filings, proof of claim, reaffirmations,
--         Chapter 13 trustee payments
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- DIM_BANKRUPTCY_CHAPTER
-- Chapter type reference (7, 11, 12, 13)
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_BANKRUPTCY_CHAPTER]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_BANKRUPTCY_CHAPTER];
GO
CREATE TABLE [dbo].[DIM_BANKRUPTCY_CHAPTER] (
    [BANKRUPTCY_CHAPTER_SK]          INT            NOT NULL IDENTITY(1,1),
    [CHAPTER_CD]                     VARCHAR(5)     NOT NULL,   -- '7', '11', '12', '13'
    [CHAPTER_NM]                     NVARCHAR(50)   NOT NULL,
    [CHAPTER_DESC]                   NVARCHAR(1000) NULL,
    [LIQUIDATION_IND]                CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_DBC_LIQ]  CHECK ([LIQUIDATION_IND]    IN ('Y','N')),
    [REORGANIZATION_IND]             CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_DBC_REORG] CHECK ([REORGANIZATION_IND] IN ('Y','N')),
    [TYPICAL_DURATION_MONTHS_NBR]    SMALLINT       NULL,
    [AUTO_LOAN_TREATMENT_DESC]       NVARCHAR(1000) NULL,
    [CREATE_TS]                      DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_BANKRUPTCY_CHAPTER] PRIMARY KEY CLUSTERED ([BANKRUPTCY_CHAPTER_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DBC_CD] ON [dbo].[DIM_BANKRUPTCY_CHAPTER] ([CHAPTER_CD]);
GO

-- ============================================================
-- FACT_BANKRUPTCY
-- One row per bankruptcy filing associated with a loan
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_BANKRUPTCY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_BANKRUPTCY];
GO
CREATE TABLE [dbo].[FACT_BANKRUPTCY] (
    [BANKRUPTCY_SK]                      INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]                    INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [CUSTOMER_SK]                        INT             NOT NULL,   -- FK -> DIM_CUSTOMER (filing debtor)
    [CASE_NBR]                           VARCHAR(30)     NOT NULL,   -- Court-assigned case number
    [CHAPTER_CD]                         VARCHAR(5)      NOT NULL,   -- FK lookup via DIM_BANKRUPTCY_CHAPTER
    [FILING_DT_SK]                       INT             NOT NULL,   -- FK -> DIM_DATE
    [NOTIFICATION_RECEIVED_DT_SK]        INT             NULL,       -- FK -> DIM_DATE: when lender notified
    [BANKRUPTCY_COURT_NM]                NVARCHAR(100)   NULL,
    [DISTRICT_CD]                        VARCHAR(30)     NULL,       -- Judicial district
    [STATE_CD]                           CHAR(2)         NULL,
    [TRUSTEE_NM]                         NVARCHAR(100)   NULL,
    [DEBTOR_ATTORNEY_NM]                 NVARCHAR(100)   NULL,
    [DEBTOR_ATTORNEY_FIRM_NM]            NVARCHAR(100)   NULL,
    [AUTOMATIC_STAY_IND]                 CHAR(1)         NOT NULL DEFAULT 'Y' CONSTRAINT [CK_FBK_STAY]     CHECK ([AUTOMATIC_STAY_IND]     IN ('Y','N')),
    [AUTOMATIC_STAY_DT_SK]               INT             NULL,       -- FK -> DIM_DATE: stay effective date
    [STAY_LIFTED_DT_SK]                  INT             NULL,       -- FK -> DIM_DATE; NULL if still in effect
    [MOTION_FOR_RELIEF_FILED_DT_SK]      INT             NULL,       -- FK -> DIM_DATE
    [MOTION_FOR_RELIEF_GRANTED_DT_SK]    INT             NULL,       -- FK -> DIM_DATE
    [SURRENDER_VEHICLE_IND]              CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FBK_SURR]     CHECK ([SURRENDER_VEHICLE_IND]   IN ('Y','N')),
    [REAFFIRMATION_FILED_IND]            CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FBK_REAFF]    CHECK ([REAFFIRMATION_FILED_IND] IN ('Y','N')),
    [CRAMDOWN_IND]                       CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FBK_CRAM]     CHECK ([CRAMDOWN_IND]            IN ('Y','N')),
    [CRAMDOWN_VALUE_AMT]                 DECIMAL(12,2)   NULL,       -- Court-approved collateral value (cramdown)
    [PLAN_PAYMENT_AMT]                   DECIMAL(10,2)   NULL,       -- Monthly plan payment through trustee
    [PLAN_INTEREST_RATE_PCT]             DECIMAL(7,4)    NULL,       -- Till rate for Ch13 plan
    [PLAN_CONFIRMED_DT_SK]               INT             NULL,       -- FK -> DIM_DATE: Ch13 plan confirmation
    [DISCHARGE_DT_SK]                    INT             NULL,       -- FK -> DIM_DATE; NULL if not discharged
    [DISMISSAL_DT_SK]                    INT             NULL,       -- FK -> DIM_DATE; NULL if not dismissed
    [CONVERSION_DT_SK]                   INT             NULL,       -- FK -> DIM_DATE (if chapter converted)
    [CONVERTED_TO_CHAPTER_CD]            VARCHAR(5)      NULL,
    [OUTCOME_CD]                         VARCHAR(20)     NULL,       -- Active, Discharged, Dismissed, Converted, Reaffirmed
    [CLAIM_SECURED_AMT]                  DECIMAL(12,2)   NULL,
    [CLAIM_UNSECURED_AMT]                DECIMAL(12,2)   NULL,
    [BANKRUPTCY_ATTORNEY_NM]             NVARCHAR(100)   NULL,       -- Lender's BK counsel
    [ATTORNEY_FEES_AMT]                  DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [MONTHS_IN_BANKRUPTCY_NBR]           SMALLINT        NULL,
    [PRIOR_BANKRUPTCY_CNT]               SMALLINT        NOT NULL DEFAULT 0,
    [CREATE_TS]                          DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                          DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]                   VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_BANKRUPTCY] PRIMARY KEY CLUSTERED ([BANKRUPTCY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FBK_LOAN_SK]     ON [dbo].[FACT_BANKRUPTCY] ([LOAN_ACCOUNT_SK]);
CREATE NONCLUSTERED INDEX [IX_FBK_FILING_DT]   ON [dbo].[FACT_BANKRUPTCY] ([FILING_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FBK_CHAPTER]     ON [dbo].[FACT_BANKRUPTCY] ([CHAPTER_CD], [FILING_DT_SK]);
GO

-- ============================================================
-- FACT_PROOF_OF_CLAIM
-- POC filings - one row per POC per bankruptcy case
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_PROOF_OF_CLAIM]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_PROOF_OF_CLAIM];
GO
CREATE TABLE [dbo].[FACT_PROOF_OF_CLAIM] (
    [PROOF_OF_CLAIM_SK]              INT             NOT NULL IDENTITY(1,1),
    [BANKRUPTCY_SK]                  INT             NOT NULL,   -- FK -> FACT_BANKRUPTCY
    [LOAN_ACCOUNT_SK]                INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [CLAIM_FILED_DT_SK]              INT             NOT NULL,   -- FK -> DIM_DATE
    [CLAIMS_BAR_DT_SK]               INT             NULL,       -- FK -> DIM_DATE: deadline to file
    [CLAIM_TYPE_CD]                  VARCHAR(20)     NULL,       -- Secured, Unsecured, Priority, Mixed
    [TOTAL_CLAIM_AMT]                DECIMAL(12,2)   NOT NULL,
    [SECURED_CLAIM_AMT]              DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [UNSECURED_CLAIM_AMT]            DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [COLLATERAL_VALUE_AMT]           DECIMAL(10,2)   NULL,
    [PRE_PETITION_ARREARAGE_AMT]     DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [POST_PETITION_DEFAULT_AMT]      DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [INTEREST_RATE_PCT]              DECIMAL(7,4)    NULL,
    [CLAIM_OBJECTION_IND]            CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FPOC_OBJ]   CHECK ([CLAIM_OBJECTION_IND]          IN ('Y','N')),
    [CLAIM_OBJECTION_RESOLVED_IND]   CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FPOC_RES]   CHECK ([CLAIM_OBJECTION_RESOLVED_IND] IN ('Y','N')),
    [CLAIM_ALLOWED_AMT]              DECIMAL(12,2)   NULL,       -- Court-allowed amount
    [AMENDED_POC_IND]                CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FPOC_AMEND] CHECK ([AMENDED_POC_IND]              IN ('Y','N')),
    [AMENDED_REASON_TXT]             NVARCHAR(500)   NULL,
    [FILED_BY_ATTORNEY_NM]           NVARCHAR(100)   NULL,
    [PACER_DOCUMENT_ID]              VARCHAR(50)     NULL,       -- PACER (federal court) document reference
    [CREATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]               VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_PROOF_OF_CLAIM] PRIMARY KEY CLUSTERED ([PROOF_OF_CLAIM_SK])
);
CREATE NONCLUSTERED INDEX [IX_FPOC_BK_SK]    ON [dbo].[FACT_PROOF_OF_CLAIM] ([BANKRUPTCY_SK]);
CREATE NONCLUSTERED INDEX [IX_FPOC_LOAN_SK]  ON [dbo].[FACT_PROOF_OF_CLAIM] ([LOAN_ACCOUNT_SK]);
GO

-- ============================================================
-- FACT_REAFFIRMATION
-- Reaffirmation agreement tracking (Chapter 7)
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_REAFFIRMATION]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_REAFFIRMATION];
GO
CREATE TABLE [dbo].[FACT_REAFFIRMATION] (
    [REAFFIRMATION_SK]           INT             NOT NULL IDENTITY(1,1),
    [BANKRUPTCY_SK]              INT             NOT NULL,   -- FK -> FACT_BANKRUPTCY
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [AGREEMENT_SENT_DT_SK]       INT             NULL,       -- FK -> DIM_DATE
    [AGREEMENT_SIGNED_DT_SK]     INT             NULL,       -- FK -> DIM_DATE
    [AGREEMENT_FILED_DT_SK]      INT             NULL,       -- FK -> DIM_DATE
    [COURT_APPROVED_DT_SK]       INT             NULL,       -- FK -> DIM_DATE
    [REAFFIRMED_BALANCE_AMT]     DECIMAL(12,2)   NULL,
    [REAFFIRMED_RATE_PCT]        DECIMAL(7,4)    NULL,
    [REAFFIRMED_PAYMENT_AMT]     DECIMAL(10,2)   NULL,
    [STATUS_CD]                  VARCHAR(20)     NOT NULL,   -- Sent, Signed, Filed, Approved, Rejected, Rescinded
    [RESCISSION_DT_SK]           INT             NULL,       -- FK -> DIM_DATE: borrower rescinded (60-day window)
    [COURT_APPROVAL_REQUIRED_IND] CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_FRA_COURT] CHECK ([COURT_APPROVAL_REQUIRED_IND] IN ('Y','N')),
    [DEBTOR_REPRESENTED_IND]     CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FRA_REP]   CHECK ([DEBTOR_REPRESENTED_IND]        IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_REAFFIRMATION] PRIMARY KEY CLUSTERED ([REAFFIRMATION_SK])
);
CREATE NONCLUSTERED INDEX [IX_FRA_BK_SK]   ON [dbo].[FACT_REAFFIRMATION] ([BANKRUPTCY_SK]);
GO

-- ============================================================
-- FACT_BK_TRUSTEE_PAYMENT
-- Chapter 13 trustee plan payment receipts
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_BK_TRUSTEE_PAYMENT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_BK_TRUSTEE_PAYMENT];
GO
CREATE TABLE [dbo].[FACT_BK_TRUSTEE_PAYMENT] (
    [BK_TRUSTEE_PAYMENT_SK]      INT             NOT NULL IDENTITY(1,1),
    [BANKRUPTCY_SK]              INT             NOT NULL,   -- FK -> FACT_BANKRUPTCY
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [PAYMENT_DT_SK]              INT             NOT NULL,   -- FK -> DIM_DATE
    [PAYMENT_PERIOD_YYYYMM]      INT             NOT NULL,   -- Plan period this payment covers
    [TRUSTEE_PAYMENT_AMT]        DECIMAL(10,2)   NOT NULL,
    [PRINCIPAL_APPLIED_AMT]      DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [INTEREST_APPLIED_AMT]       DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [ARREARAGE_APPLIED_AMT]      DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [PLAN_MONTH_NBR]             SMALLINT        NULL,       -- Month number within the plan (1-60)
    [TRUSTEE_NM]                 NVARCHAR(100)   NULL,
    [CHECK_NBR]                  VARCHAR(20)     NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_BK_TRUSTEE_PAYMENT] PRIMARY KEY CLUSTERED ([BK_TRUSTEE_PAYMENT_SK])
);
CREATE NONCLUSTERED INDEX [IX_FBKTP_BK_SK]    ON [dbo].[FACT_BK_TRUSTEE_PAYMENT] ([BANKRUPTCY_SK], [PAYMENT_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FBKTP_LOAN_SK]  ON [dbo].[FACT_BK_TRUSTEE_PAYMENT] ([LOAN_ACCOUNT_SK]);
GO

PRINT 'Bankruptcy fact tables created successfully.';
GO
