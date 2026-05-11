-- ============================================================
-- Auto Finance Analytics - Insurance Fact Tables
-- SQL Server 2019+
-- Run after: 03_fact_loan_servicing.sql
-- Domain: GAP, CPI, credit life/disability policies
--         and claims, CPI compliance monitoring
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- DIM_INSURANCE_TYPE
-- Insurance product type reference
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_INSURANCE_TYPE]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_INSURANCE_TYPE];
GO
CREATE TABLE [dbo].[DIM_INSURANCE_TYPE] (
    [INSURANCE_TYPE_SK]      INT            NOT NULL IDENTITY(1,1),
    [INSURANCE_TYPE_CD]      VARCHAR(20)    NOT NULL,   -- GAP, CPI, Credit Life, Credit Disability, Physical Damage
    [INSURANCE_TYPE_NM]      NVARCHAR(50)   NOT NULL,
    [INSURANCE_CATEGORY_CD]  VARCHAR(20)    NULL,       -- Collateral, Credit, Ancillary
    [PROVIDER_NM]            NVARCHAR(100)  NULL,
    [COVERAGE_DESC]          NVARCHAR(1000) NULL,
    [FINANCED_IND]           CHAR(1)        NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIT_FIN]    CHECK ([FINANCED_IND]  IN ('Y','N')),
    [REQUIRED_IND]           CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIT_REQ]    CHECK ([REQUIRED_IND]  IN ('Y','N')),
    [ACTIVE_IND]             CHAR(1)        NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIT_ACTIVE] CHECK ([ACTIVE_IND]    IN ('Y','N')),
    [CREATE_TS]              DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]              DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_INSURANCE_TYPE] PRIMARY KEY CLUSTERED ([INSURANCE_TYPE_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIT_CD] ON [dbo].[DIM_INSURANCE_TYPE] ([INSURANCE_TYPE_CD]);
GO

-- ============================================================
-- FACT_INSURANCE_POLICY
-- One row per insurance policy associated with a loan
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_INSURANCE_POLICY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_INSURANCE_POLICY];
GO
CREATE TABLE [dbo].[FACT_INSURANCE_POLICY] (
    [INSURANCE_POLICY_SK]        INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [INSURANCE_TYPE_SK]          INT             NOT NULL,   -- FK -> DIM_INSURANCE_TYPE
    [POLICY_NBR]                 VARCHAR(30)     NULL,       -- Insurer's policy number
    [PROVIDER_NM]                NVARCHAR(100)   NULL,       -- Insurance carrier name
    [POLICY_STATUS_CD]           VARCHAR(20)     NOT NULL,   -- Active, Cancelled, Expired, Claimed
    [EFFECTIVE_DT_SK]            INT             NOT NULL,   -- FK -> DIM_DATE
    [EXPIRATION_DT_SK]           INT             NULL,       -- FK -> DIM_DATE
    [CANCELLATION_DT_SK]         INT             NULL,       -- FK -> DIM_DATE; NULL if active
    [CANCELLATION_REASON_CD]     VARCHAR(30)     NULL,       -- Loan Payoff, Customer Request, GAP Claim Paid
    [PREMIUM_AMOUNT_AMT]         DECIMAL(8,2)    NULL,
    [PREMIUM_FINANCED_IND]       CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FIP_FIN]   CHECK ([PREMIUM_FINANCED_IND] IN ('Y','N')),
    [PREMIUM_FINANCED_AMT]       DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [PREMIUM_PAID_AMT]           DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [REFUND_AMT]                 DECIMAL(8,2)    NOT NULL DEFAULT 0,   -- Pro-rated refund on cancellation
    [COVERAGE_AMOUNT_AMT]        DECIMAL(10,2)   NULL,       -- Maximum benefit limit USD
    [DEDUCTIBLE_AMT]             DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [VEHICLE_SK]                 INT             NULL,       -- FK -> DIM_VEHICLE (collateral covered)
    [BORROWER_CUST_SK]           INT             NULL,       -- FK -> DIM_CUSTOMER (insured party)
    [CPI_FORCED_IND]             CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FIP_FORCE] CHECK ([CPI_FORCED_IND]      IN ('Y','N')),
    [CPI_FORCE_PLACED_DT_SK]     INT             NULL,       -- FK -> DIM_DATE
    [CPI_VOLUNTARY_IND]          CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FIP_VOL]   CHECK ([CPI_VOLUNTARY_IND]   IN ('Y','N')),
    [EVIDENCE_OF_INSURANCE_DT_SK] INT            NULL,       -- FK -> DIM_DATE: EOI received
    [DEALER_SK]                  INT             NULL,       -- FK -> DIM_DEALER (where product was sold)
    [F_AND_I_PRODUCT_IND]        CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FIP_FNI]   CHECK ([F_AND_I_PRODUCT_IND] IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_INSURANCE_POLICY] PRIMARY KEY CLUSTERED ([INSURANCE_POLICY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FIP_LOAN_SK]        ON [dbo].[FACT_INSURANCE_POLICY] ([LOAN_ACCOUNT_SK]);
CREATE NONCLUSTERED INDEX [IX_FIP_TYPE_STATUS]    ON [dbo].[FACT_INSURANCE_POLICY] ([INSURANCE_TYPE_SK], [POLICY_STATUS_CD]);
GO

-- ============================================================
-- FACT_INSURANCE_CLAIM
-- Insurance claim events against a policy
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_INSURANCE_CLAIM]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_INSURANCE_CLAIM];
GO
CREATE TABLE [dbo].[FACT_INSURANCE_CLAIM] (
    [INSURANCE_CLAIM_SK]             INT             NOT NULL IDENTITY(1,1),
    [INSURANCE_POLICY_SK]            INT             NOT NULL,   -- FK -> FACT_INSURANCE_POLICY
    [LOAN_ACCOUNT_SK]                INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [CLAIM_NBR]                      VARCHAR(30)     NULL,
    [LOSS_EVENT_DT_SK]               INT             NULL,       -- FK -> DIM_DATE: accident/loss date
    [CLAIM_FILED_DT_SK]              INT             NOT NULL,   -- FK -> DIM_DATE
    [CLAIM_APPROVED_DT_SK]           INT             NULL,       -- FK -> DIM_DATE
    [CLAIM_PAID_DT_SK]               INT             NULL,       -- FK -> DIM_DATE
    [CLAIM_STATUS_CD]                VARCHAR(20)     NOT NULL,   -- Filed, Under Review, Approved, Paid, Denied, Withdrawn
    [CLAIM_TYPE_CD]                  VARCHAR(30)     NULL,       -- Total Loss, GAP, Death, Disability, Involuntary Unemployment
    [TOTAL_LOSS_IND]                 CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FIC_TL]  CHECK ([TOTAL_LOSS_IND] IN ('Y','N')),
    [LOSS_TYPE_CD]                   VARCHAR(20)     NULL,       -- Collision, Comprehensive, Theft, Flood, Fire
    [PRIMARY_INSURANCE_SETTLEMENT_AMT] DECIMAL(10,2) NULL,       -- Primary carrier (borrower's own insurance) payment
    [GAP_CLAIM_AMOUNT_AMT]           DECIMAL(10,2)   NULL,       -- Amount submitted to GAP carrier
    [GAP_APPROVED_AMOUNT_AMT]        DECIMAL(10,2)   NULL,       -- Approved GAP benefit
    [LOAN_BALANCE_AT_LOSS_AMT]       DECIMAL(12,2)   NULL,
    [VEHICLE_ACV_AMT]                DECIMAL(10,2)   NULL,       -- Actual Cash Value at time of loss
    [DEFICIENCY_COVERED_AMT]         DECIMAL(10,2)   NULL,       -- Deficiency covered by GAP
    [DENIAL_REASON_CD]               VARCHAR(30)     NULL,
    [CLAIM_PAYMENT_SK]               INT             NULL,       -- FK -> FACT_PAYMENT (proceeds applied to loan)
    [CPI_LOSS_AMOUNT_AMT]            DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [CREDIT_LIFE_BENEFIT_AMT]        DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [CREDIT_DISABILITY_BENEFIT_AMT]  DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [DISABILITY_START_DT_SK]         INT             NULL,       -- FK -> DIM_DATE
    [DISABILITY_END_DT_SK]           INT             NULL,       -- FK -> DIM_DATE
    [CREATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]               VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_INSURANCE_CLAIM] PRIMARY KEY CLUSTERED ([INSURANCE_CLAIM_SK])
);
CREATE NONCLUSTERED INDEX [IX_FIC_POLICY_SK]  ON [dbo].[FACT_INSURANCE_CLAIM] ([INSURANCE_POLICY_SK]);
CREATE NONCLUSTERED INDEX [IX_FIC_LOAN_SK]    ON [dbo].[FACT_INSURANCE_CLAIM] ([LOAN_ACCOUNT_SK]);
GO

-- ============================================================
-- FACT_CPI_MONITORING
-- CPI compliance tracking - borrower insurance verification
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_CPI_MONITORING]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_CPI_MONITORING];
GO
CREATE TABLE [dbo].[FACT_CPI_MONITORING] (
    [CPI_MONITORING_SK]          INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [MONITORING_DT_SK]           INT             NOT NULL,   -- FK -> DIM_DATE
    [INSURANCE_STATUS_CD]        VARCHAR(20)     NOT NULL,   -- Insured, Lapsed, Unknown, Force-Placed
    [BORROWER_CARRIER_NM]        NVARCHAR(100)   NULL,
    [BORROWER_POLICY_NBR]        VARCHAR(30)     NULL,
    [BORROWER_COVERAGE_START_DT_SK] INT          NULL,       -- FK -> DIM_DATE
    [BORROWER_COVERAGE_END_DT_SK]   INT          NULL,       -- FK -> DIM_DATE
    [LAPSE_DT_SK]                INT             NULL,       -- FK -> DIM_DATE: when coverage lapsed
    [NOTICE_1_SENT_DT_SK]        INT             NULL,       -- FK -> DIM_DATE: 1st lapse notice
    [NOTICE_2_SENT_DT_SK]        INT             NULL,       -- FK -> DIM_DATE: 2nd lapse notice
    [FORCE_PLACE_DT_SK]          INT             NULL,       -- FK -> DIM_DATE: when CPI was force-placed
    [CPI_PREMIUM_CHARGED_AMT]    DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [DAYS_UNINSURED_NBR]         SMALLINT        NOT NULL DEFAULT 0,
    [MONITORING_SOURCE_CD]       VARCHAR(20)     NULL,       -- Lender Exchange, IMS, CLUE, Manual
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_CPI_MONITORING] PRIMARY KEY CLUSTERED ([CPI_MONITORING_SK])
);
CREATE NONCLUSTERED INDEX [IX_FCPI_LOAN_DT] ON [dbo].[FACT_CPI_MONITORING] ([LOAN_ACCOUNT_SK], [MONITORING_DT_SK]);
GO

PRINT 'Insurance fact tables created successfully.';
GO
