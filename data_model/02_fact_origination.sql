-- ============================================================
-- Auto Finance Analytics - Origination Fact Tables
-- SQL Server 2019+
-- Run after: 01_dim_tables.sql
-- Domain: Credit applications, underwriting decisions,
--         bureau inquiries, dealer reserve
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- FACT_LOAN_APPLICATION
-- One row per credit application submitted
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_LOAN_APPLICATION]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_LOAN_APPLICATION];
GO
CREATE TABLE [dbo].[FACT_LOAN_APPLICATION] (
    [LOAN_APPLICATION_SK]        INT             NOT NULL IDENTITY(1,1),
    [APPLICATION_ID]             VARCHAR(30)     NOT NULL,   -- Source system application ID (unique)
    [APPLICATION_DT_SK]          INT             NOT NULL,   -- FK -> DIM_DATE: date submitted
    [APPLICATION_TIME_TM]        TIME(0)         NULL,       -- Time of day application was submitted
    [DEALER_SK]                  INT             NOT NULL,   -- FK -> DIM_DEALER
    [BORROWER_CUST_SK]           INT             NOT NULL,   -- FK -> DIM_CUSTOMER (primary borrower)
    [COBORROWER_CUST_SK]         INT             NULL,       -- FK -> DIM_CUSTOMER (co-borrower; NULL if none)
    [VEHICLE_SK]                 INT             NOT NULL,   -- FK -> DIM_VEHICLE
    [PRODUCT_SK]                 INT             NOT NULL,   -- FK -> DIM_PRODUCT
    [CREDIT_TIER_SK]             INT             NULL,       -- FK -> DIM_CREDIT_TIER (assigned after decision)
    [CHANNEL_CD]                 VARCHAR(20)     NULL,       -- Dealer, Online, Direct, Indirect, Captive
    [APPLICATION_SOURCE_CD]      VARCHAR(30)     NULL,       -- DealerSocket, RouteOne, CUDL, Direct Portal
    [VEHICLE_CONDITION_CD]       VARCHAR(5)      NULL CONSTRAINT [CK_FACT_LA_COND] CHECK ([VEHICLE_CONDITION_CD] IN ('New','Used','CPO')),
    [VEHICLE_PURCHASE_PRICE_AMT] DECIMAL(10,2)  NULL,       -- Agreed vehicle purchase price USD
    [TRADE_IN_VALUE_AMT]         DECIMAL(10,2)  NULL,       -- Trade-in allowance USD
    [TRADE_IN_PAYOFF_AMT]        DECIMAL(10,2)  NULL,       -- Existing lien payoff on trade-in USD
    [TRADE_IN_EQUITY_AMT]        DECIMAL(10,2)  NULL,       -- Net trade equity = value - payoff
    [DOWN_PAYMENT_AMT]           DECIMAL(10,2)  NULL,       -- Cash down payment USD
    [AMOUNT_FINANCED_AMT]        DECIMAL(10,2)  NULL,       -- Requested loan amount USD
    [REQUESTED_TERM_MONTHS_NBR]  SMALLINT        NULL,       -- Requested loan term in months
    [REQUESTED_RATE_PCT]         DECIMAL(7,4)   NULL,       -- Interest rate requested by dealer
    [BUY_RATE_PCT]               DECIMAL(7,4)   NULL,       -- Lender buy rate offered
    [DEALER_RESERVE_AMT]         DECIMAL(10,2)  NULL,       -- Dealer markup/participation USD
    [APR_PCT]                    DECIMAL(7,4)   NULL,       -- Annual Percentage Rate (Reg Z)
    [ESTIMATED_PAYMENT_AMT]      DECIMAL(10,2)  NULL,       -- Estimated monthly payment USD
    [BORROWER_FICO_SCORE_NBR]    SMALLINT        NULL,       -- Primary borrower FICO at application
    [COBORROWER_FICO_SCORE_NBR]  SMALLINT        NULL,       -- Co-borrower FICO at application
    [BORROWER_INCOME_AMT]        DECIMAL(10,2)  NULL,       -- Borrower verified monthly gross income USD
    [COBORROWER_INCOME_AMT]      DECIMAL(10,2)  NULL,       -- Co-borrower verified monthly gross income USD
    [TOTAL_INCOME_AMT]           DECIMAL(10,2)  NULL,       -- Combined household monthly income USD
    [DEBT_TO_INCOME_PCT]         DECIMAL(5,2)   NULL,       -- DTI ratio at application (%)
    [PAYMENT_TO_INCOME_PCT]      DECIMAL(5,2)   NULL,       -- PTI ratio at application (%)
    [LOAN_TO_VALUE_PCT]          DECIMAL(5,2)   NULL,       -- LTV = amount financed / vehicle value (%)
    [BACKEND_PRODUCT_CD]         VARCHAR(30)    NULL,       -- F&I product bundle code
    [BACKEND_PRODUCT_AMT]        DECIMAL(10,2)  NULL,       -- Total F&I backend products financed USD
    [APPLICATION_STATUS_CD]      VARCHAR(20)    NOT NULL,   -- Pending, Approved, Declined, Countered, Withdrawn, Funded
    [DECISION_DT_SK]             INT             NULL,       -- FK -> DIM_DATE: date of credit decision
    [FUNDED_DT_SK]               INT             NULL,       -- FK -> DIM_DATE: date loan funded; NULL if not funded
    [LOAN_ACCOUNT_SK]            INT             NULL,       -- FK -> FACT_LOAN_ACCOUNT; NULL if not funded
    [STIPULATIONS_CNT]           SMALLINT        NULL DEFAULT 0, -- Number of conditions required
    [STIP_CLEARED_CNT]           SMALLINT        NULL DEFAULT 0, -- Number of conditions cleared
    [TIME_TO_DECISION_HOURS_NBR] DECIMAL(6,2)   NULL,       -- Hours from submission to decision
    [TIME_TO_FUND_HOURS_NBR]     DECIMAL(6,2)   NULL,       -- Hours from approval to funding
    [CREATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)    NOT NULL,
    CONSTRAINT [PK_FACT_LOAN_APPLICATION] PRIMARY KEY CLUSTERED ([LOAN_APPLICATION_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FACT_LA_APP_ID]        ON [dbo].[FACT_LOAN_APPLICATION] ([APPLICATION_ID]);
CREATE NONCLUSTERED INDEX [IX_FACT_LA_APP_DT]               ON [dbo].[FACT_LOAN_APPLICATION] ([APPLICATION_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FACT_LA_DEALER]               ON [dbo].[FACT_LOAN_APPLICATION] ([DEALER_SK], [APPLICATION_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FACT_LA_BORROWER]             ON [dbo].[FACT_LOAN_APPLICATION] ([BORROWER_CUST_SK]);
CREATE NONCLUSTERED INDEX [IX_FACT_LA_STATUS]               ON [dbo].[FACT_LOAN_APPLICATION] ([APPLICATION_STATUS_CD], [APPLICATION_DT_SK]);
GO

-- ============================================================
-- FACT_CREDIT_DECISION
-- One row per decision event per application
-- (Initial, counter, re-decision each get a row)
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_CREDIT_DECISION]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_CREDIT_DECISION];
GO
CREATE TABLE [dbo].[FACT_CREDIT_DECISION] (
    [CREDIT_DECISION_SK]             INT            NOT NULL IDENTITY(1,1),
    [LOAN_APPLICATION_SK]            INT            NOT NULL,   -- FK -> FACT_LOAN_APPLICATION
    [DECISION_SEQUENCE_NBR]          SMALLINT       NOT NULL DEFAULT 1,  -- 1=first decision, 2=re-decision
    [DECISION_DT_SK]                 INT            NOT NULL,   -- FK -> DIM_DATE
    [DECISION_TIME_TM]               TIME(0)        NULL,
    [UNDERWRITER_EMPLOYEE_SK]        INT            NULL,       -- FK -> DIM_EMPLOYEE; NULL if auto-decisioned
    [DECISION_METHOD_CD]             VARCHAR(15)    NULL,       -- Auto, Manual, Override
    [DECISION_CD]                    VARCHAR(20)    NOT NULL,   -- Approved, Declined, Countered, Pended
    [APPROVED_AMOUNT_AMT]            DECIMAL(10,2)  NULL,       -- Approved loan amount USD
    [APPROVED_TERM_MONTHS_NBR]       SMALLINT       NULL,
    [APPROVED_RATE_PCT]              DECIMAL(7,4)   NULL,       -- Approved buy rate (%)
    [MAX_RATE_PCT]                   DECIMAL(7,4)   NULL,       -- Maximum allowable contract rate (%)
    [CREDIT_TIER_SK]                 INT            NULL,       -- FK -> DIM_CREDIT_TIER
    [SCORECARD_SCORE_NBR]            SMALLINT       NULL,       -- Internal model score
    [SCORECARD_VERSION_CD]           VARCHAR(20)    NULL,       -- Scorecard version used
    [FICO_SCORE_USED_NBR]            SMALLINT       NULL,       -- FICO score used in decision
    [BUREAU_PULLED_CD]               VARCHAR(20)    NULL,       -- Equifax, Experian, TransUnion, Tri-Merge
    [DECLINE_REASON_1_CD]            VARCHAR(30)    NULL,       -- Primary adverse action reason
    [DECLINE_REASON_2_CD]            VARCHAR(30)    NULL,       -- Secondary adverse action reason
    [DECLINE_REASON_3_CD]            VARCHAR(30)    NULL,       -- Tertiary adverse action reason
    [ADVERSE_ACTION_IND]             CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_FCD_AA] CHECK ([ADVERSE_ACTION_IND] IN ('Y','N')),
    [ADVERSE_ACTION_SENT_DT_SK]      INT            NULL,       -- FK -> DIM_DATE: ECOA 30-day SLA date
    [COUNTER_LTV_PCT]                DECIMAL(5,2)   NULL,       -- Counter-offer LTV requirement
    [COUNTER_DOWN_PAYMENT_AMT]       DECIMAL(10,2)  NULL,       -- Counter-offer down payment required
    [STIPULATION_1_CD]               VARCHAR(50)    NULL,       -- Required condition 1
    [STIPULATION_2_CD]               VARCHAR(50)    NULL,
    [STIPULATION_3_CD]               VARCHAR(50)    NULL,
    [EXCEPTION_IND]                  CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_FCD_EXC] CHECK ([EXCEPTION_IND] IN ('Y','N')),
    [EXCEPTION_REASON_TXT]           NVARCHAR(500)  NULL,
    [OVERRIDE_REASON_TXT]            NVARCHAR(500)  NULL,
    [ECOA_CODE_CD]                   VARCHAR(5)     NULL,       -- ECOA designator (I=Individual, J=Joint, etc.)
    [CREATE_TS]                      DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]               VARCHAR(20)    NOT NULL,
    CONSTRAINT [PK_FACT_CREDIT_DECISION] PRIMARY KEY CLUSTERED ([CREDIT_DECISION_SK])
);
CREATE NONCLUSTERED INDEX [IX_FCD_APP_SK]    ON [dbo].[FACT_CREDIT_DECISION] ([LOAN_APPLICATION_SK], [DECISION_SEQUENCE_NBR]);
CREATE NONCLUSTERED INDEX [IX_FCD_DT]        ON [dbo].[FACT_CREDIT_DECISION] ([DECISION_DT_SK]);
GO

-- ============================================================
-- FACT_CREDIT_BUREAU_INQUIRY
-- One row per credit bureau pull per application
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_CREDIT_BUREAU_INQUIRY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_CREDIT_BUREAU_INQUIRY];
GO
CREATE TABLE [dbo].[FACT_CREDIT_BUREAU_INQUIRY] (
    [INQUIRY_SK]                         INT            NOT NULL IDENTITY(1,1),
    [LOAN_APPLICATION_SK]                INT            NOT NULL,   -- FK -> FACT_LOAN_APPLICATION
    [CUSTOMER_SK]                        INT            NOT NULL,   -- FK -> DIM_CUSTOMER
    [INQUIRY_DT_SK]                      INT            NOT NULL,   -- FK -> DIM_DATE
    [BUREAU_CD]                          VARCHAR(20)    NOT NULL,   -- EFX, EXP, TU
    [INQUIRY_TYPE_CD]                    VARCHAR(15)    NULL,       -- Hard, Soft
    [FICO_SCORE_NBR]                     SMALLINT       NULL,
    [FICO_MODEL_VERSION_CD]              VARCHAR(20)    NULL,       -- FICO 8, FICO Auto 8, FICO 9, VantageScore 4
    [REASON_CODE_1_CD]                   VARCHAR(10)    NULL,       -- Score factor codes
    [REASON_CODE_2_CD]                   VARCHAR(10)    NULL,
    [REASON_CODE_3_CD]                   VARCHAR(10)    NULL,
    [REASON_CODE_4_CD]                   VARCHAR(10)    NULL,
    [TOTAL_TRADELINES_CNT]               SMALLINT       NULL,
    [OPEN_TRADELINES_CNT]                SMALLINT       NULL,
    [DEROGATORY_TRADELINES_CNT]          SMALLINT       NULL,
    [PRIOR_BANKRUPTCY_IND]               CHAR(1)        NULL CONSTRAINT [CK_FCBI_BK]   CHECK ([PRIOR_BANKRUPTCY_IND]    IN ('Y','N')),
    [PRIOR_REPOSSESSION_IND]             CHAR(1)        NULL CONSTRAINT [CK_FCBI_REPO] CHECK ([PRIOR_REPOSSESSION_IND]  IN ('Y','N')),
    [OLDEST_TRADELINE_MONTHS_NBR]        SMALLINT       NULL,       -- Age of oldest tradeline in months
    [TOTAL_AUTO_TRADELINES_CNT]          SMALLINT       NULL,
    [DELINQUENT_AUTO_TRADELINES_CNT]     SMALLINT       NULL,
    [REVOLVING_UTILIZATION_PCT]          DECIMAL(5,2)   NULL,       -- Revolving credit utilization (%)
    [TOTAL_BALANCE_AMT]                  DECIMAL(12,2)  NULL,       -- Total outstanding balance from bureau
    [MONTHLY_OBLIGATION_AMT]             DECIMAL(10,2)  NULL,       -- Total monthly debt obligations from bureau
    [INQUIRY_RESPONSE_CD]                VARCHAR(15)    NULL,       -- Hit, No Hit, Thin File, Frozen
    [RAW_REPORT_ID]                      VARCHAR(50)    NULL,       -- Bureau report reference ID
    [CREATE_TS]                          DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                          DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]                   VARCHAR(20)    NOT NULL,
    CONSTRAINT [PK_FACT_CREDIT_BUREAU_INQUIRY] PRIMARY KEY CLUSTERED ([INQUIRY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FCBI_APP_SK]  ON [dbo].[FACT_CREDIT_BUREAU_INQUIRY] ([LOAN_APPLICATION_SK]);
CREATE NONCLUSTERED INDEX [IX_FCBI_CUST_SK] ON [dbo].[FACT_CREDIT_BUREAU_INQUIRY] ([CUSTOMER_SK], [INQUIRY_DT_SK]);
GO

-- ============================================================
-- FACT_DEALER_RESERVE
-- Dealer markup / participation tracking per funded loan
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_DEALER_RESERVE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_DEALER_RESERVE];
GO
CREATE TABLE [dbo].[FACT_DEALER_RESERVE] (
    [DEALER_RESERVE_SK]          INT            NOT NULL IDENTITY(1,1),
    [LOAN_APPLICATION_SK]        INT            NOT NULL,   -- FK -> FACT_LOAN_APPLICATION
    [DEALER_SK]                  INT            NOT NULL,   -- FK -> DIM_DEALER
    [FUNDED_DT_SK]               INT            NOT NULL,   -- FK -> DIM_DATE
    [BUY_RATE_PCT]               DECIMAL(7,4)   NULL,       -- Lender buy rate (%)
    [CONTRACT_RATE_PCT]          DECIMAL(7,4)   NULL,       -- Customer contract rate (%)
    [DEALER_MARKUP_PCT]          DECIMAL(7,4)   NULL,       -- Rate spread = contract - buy (%)
    [DEALER_RESERVE_METHOD_CD]   VARCHAR(20)    NULL,       -- Flat, Spread, Per Point
    [DEALER_RESERVE_AMT]         DECIMAL(10,2)  NULL,       -- Total dealer reserve earned USD
    [DEALER_RESERVE_PAID_AMT]    DECIMAL(10,2)  NULL DEFAULT 0, -- Amount paid to dealer USD
    [DEALER_RESERVE_HELD_AMT]    DECIMAL(10,2)  NULL DEFAULT 0, -- Held pending clawback period USD
    [CLAWBACK_PERIOD_MONTHS_NBR] SMALLINT       NULL,       -- Clawback window in months
    [CLAWBACK_AMOUNT_AMT]        DECIMAL(10,2)  NULL DEFAULT 0, -- Amount clawed back USD
    [RESERVE_PAID_DT_SK]         INT            NULL,       -- FK -> DIM_DATE: payment to dealer
    [CREATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)    NOT NULL,
    CONSTRAINT [PK_FACT_DEALER_RESERVE] PRIMARY KEY CLUSTERED ([DEALER_RESERVE_SK])
);
CREATE NONCLUSTERED INDEX [IX_FDR_DEALER_DT] ON [dbo].[FACT_DEALER_RESERVE] ([DEALER_SK], [FUNDED_DT_SK]);
GO

PRINT 'Origination fact tables created successfully.';
GO
