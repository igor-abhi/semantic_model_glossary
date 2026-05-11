-- ============================================================
-- Auto Finance Analytics - Payment Fact Tables
-- SQL Server 2019+
-- Run after: 03_fact_loan_servicing.sql
-- Domain: Payment transactions, reversals, fees,
--         autopay enrollment, payoff quotes
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- FACT_PAYMENT
-- One row per payment posting event
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_PAYMENT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_PAYMENT];
GO
CREATE TABLE [dbo].[FACT_PAYMENT] (
    [PAYMENT_SK]                     INT             NOT NULL IDENTITY(1,1),
    [PAYMENT_ID]                     VARCHAR(30)     NOT NULL,   -- Source system transaction ID
    [LOAN_ACCOUNT_SK]                INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [PAYMENT_DT_SK]                  INT             NOT NULL,   -- FK -> DIM_DATE: posting date
    [EFFECTIVE_DT_SK]                INT             NULL,       -- FK -> DIM_DATE: effective date (may differ)
    [DUE_DT_SK]                      INT             NULL,       -- FK -> DIM_DATE: due date this payment satisfies
    [PAYMENT_METHOD_SK]              INT             NOT NULL,   -- FK -> DIM_PAYMENT_METHOD
    [PAYMENT_TYPE_CD]                VARCHAR(20)     NULL,       -- Scheduled, Unscheduled, Curtailment, Payoff, Insurance, Recovery
    [PAYMENT_CHANNEL_CD]             VARCHAR(20)     NULL,       -- IVR, Online Portal, Mobile App, Mail, Dealer, Agent, Auto-ACH
    [TOTAL_PAYMENT_AMT]              DECIMAL(10,2)   NOT NULL,   -- Total payment amount USD
    [PRINCIPAL_APPLIED_AMT]          DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [INTEREST_APPLIED_AMT]           DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [FEES_APPLIED_AMT]               DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [LATE_CHARGE_APPLIED_AMT]        DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [SUSPENSE_AMT]                   DECIMAL(10,2)   NOT NULL DEFAULT 0, -- Held in suspense (partial payment)
    [UNAPPLIED_AMT]                  DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [DAYS_PAST_DUE_AT_PAYMENT_NBR]   SMALLINT        NOT NULL DEFAULT 0,
    [PAYMENT_STATUS_CD]              VARCHAR(20)     NOT NULL,   -- Cleared, Returned, Reversed, Void, Pending
    [CONFIRMATION_NBR]               VARCHAR(30)     NULL,       -- Customer-facing confirmation number
    [CHECK_NBR]                      VARCHAR(20)     NULL,       -- Check number for paper payments
    [ROUTING_NBR]                    CHAR(9)         NULL,       -- Bank routing number (ACH)
    [ACCOUNT_LAST4]                  CHAR(4)         NULL,       -- Last 4 of bank account (masked)
    [PROCESSOR_REFERENCE_ID]         VARCHAR(50)     NULL,       -- Payment processor transaction ID
    [ENTERED_BY_EMPLOYEE_SK]         INT             NULL,       -- FK -> DIM_EMPLOYEE; NULL if self-service
    [PROMISE_TO_PAY_SK]              INT             NULL,       -- FK -> FACT_PROMISE_TO_PAY (if payment fulfilled a PTP)
    [CONVENIENCE_FEE_AMT]            DECIMAL(6,2)    NOT NULL DEFAULT 0,
    [CREATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]               VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_PAYMENT] PRIMARY KEY CLUSTERED ([PAYMENT_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FACT_PMT_ID]           ON [dbo].[FACT_PAYMENT] ([PAYMENT_ID]);
CREATE NONCLUSTERED INDEX [IX_FACT_PMT_LOAN_DT]             ON [dbo].[FACT_PAYMENT] ([LOAN_ACCOUNT_SK], [PAYMENT_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FACT_PMT_DT]                  ON [dbo].[FACT_PAYMENT] ([PAYMENT_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FACT_PMT_STATUS]              ON [dbo].[FACT_PAYMENT] ([PAYMENT_STATUS_CD], [PAYMENT_DT_SK]);
GO

-- ============================================================
-- FACT_PAYMENT_REVERSAL
-- Payment return / reversal events (NSF, stop pay, ACH return)
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_PAYMENT_REVERSAL]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_PAYMENT_REVERSAL];
GO
CREATE TABLE [dbo].[FACT_PAYMENT_REVERSAL] (
    [PAYMENT_REVERSAL_SK]                    INT             NOT NULL IDENTITY(1,1),
    [PAYMENT_SK]                             INT             NOT NULL,   -- FK -> FACT_PAYMENT (original)
    [LOAN_ACCOUNT_SK]                        INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [REVERSAL_DT_SK]                         INT             NOT NULL,   -- FK -> DIM_DATE
    [REVERSAL_REASON_CD]                     VARCHAR(20)     NOT NULL,   -- NSF, Stop Payment, ACH Return, Fraud, Error
    [ACH_RETURN_CODE_CD]                     VARCHAR(5)      NULL,       -- NACHA return code (R01, R02, R09, etc.)
    [ACH_RETURN_REASON_NM]                   NVARCHAR(100)   NULL,       -- NACHA return reason description
    [REVERSED_AMOUNT_AMT]                    DECIMAL(10,2)   NOT NULL,
    [NSF_FEE_ASSESSED_AMT]                   DECIMAL(6,2)    NOT NULL DEFAULT 0,
    [NSF_FEE_WAIVED_AMT]                     DECIMAL(6,2)    NOT NULL DEFAULT 0,
    [REVERSAL_SEQUENCE_NBR]                  SMALLINT        NOT NULL DEFAULT 1, -- 1st, 2nd, 3rd NSF on account
    [PRIOR_PRINCIPAL_BALANCE_AMT]            DECIMAL(12,2)   NULL,
    [POST_REVERSAL_PRINCIPAL_BALANCE_AMT]    DECIMAL(12,2)   NULL,
    [AUTOPAY_SUSPENDED_IND]                  CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FPR_AP] CHECK ([AUTOPAY_SUSPENDED_IND] IN ('Y','N')),
    [CREATE_TS]                              DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                              DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]                       VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_PAYMENT_REVERSAL] PRIMARY KEY CLUSTERED ([PAYMENT_REVERSAL_SK])
);
CREATE NONCLUSTERED INDEX [IX_FPR_LOAN_SK]   ON [dbo].[FACT_PAYMENT_REVERSAL] ([LOAN_ACCOUNT_SK], [REVERSAL_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FPR_PMT_SK]    ON [dbo].[FACT_PAYMENT_REVERSAL] ([PAYMENT_SK]);
GO

-- ============================================================
-- FACT_FEE_ASSESSMENT
-- Fee levy and waiver tracking
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_FEE_ASSESSMENT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_FEE_ASSESSMENT];
GO
CREATE TABLE [dbo].[FACT_FEE_ASSESSMENT] (
    [FEE_ASSESSMENT_SK]          INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [ASSESSMENT_DT_SK]           INT             NOT NULL,   -- FK -> DIM_DATE
    [FEE_TYPE_CD]                VARCHAR(30)     NOT NULL,   -- Late Charge, NSF Fee, Repo Fee, CPI Premium, Ancillary
    [FEE_AMOUNT_AMT]             DECIMAL(8,2)    NOT NULL,
    [FEE_WAIVED_AMT]             DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [FEE_PAID_AMT]               DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [FEE_OUTSTANDING_AMT]        AS ([FEE_AMOUNT_AMT] - [FEE_WAIVED_AMT] - [FEE_PAID_AMT]) PERSISTED, -- Computed column
    [WAIVER_REASON_CD]           VARCHAR(30)     NULL,       -- Goodwill, Policy, First Offense, Hardship
    [WAIVED_BY_EMPLOYEE_SK]      INT             NULL,       -- FK -> DIM_EMPLOYEE
    [PAYMENT_SK]                 INT             NULL,       -- FK -> FACT_PAYMENT that satisfied fee
    [LATE_CHARGE_GRACE_DAYS_NBR] SMALLINT        NULL,       -- Grace period before this late charge assessed
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_FEE_ASSESSMENT] PRIMARY KEY CLUSTERED ([FEE_ASSESSMENT_SK])
);
CREATE NONCLUSTERED INDEX [IX_FFA_LOAN_SK] ON [dbo].[FACT_FEE_ASSESSMENT] ([LOAN_ACCOUNT_SK], [ASSESSMENT_DT_SK]);
GO

-- ============================================================
-- FACT_AUTOPAY_ENROLLMENT
-- ACH / autopay enrollment history
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_AUTOPAY_ENROLLMENT]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_AUTOPAY_ENROLLMENT];
GO
CREATE TABLE [dbo].[FACT_AUTOPAY_ENROLLMENT] (
    [AUTOPAY_SK]                 INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [ENROLLMENT_DT_SK]           INT             NOT NULL,   -- FK -> DIM_DATE
    [CANCELLATION_DT_SK]         INT             NULL,       -- FK -> DIM_DATE; NULL if still active
    [PAYMENT_METHOD_SK]          INT             NOT NULL,   -- FK -> DIM_PAYMENT_METHOD
    [BANK_ROUTING_NBR]           CHAR(9)         NULL,       -- Masked routing number
    [BANK_ACCOUNT_LAST4]         CHAR(4)         NULL,       -- Last 4 digits of bank account
    [BANK_ACCOUNT_TYPE_CD]       VARCHAR(10)     NULL,       -- Checking, Savings
    [PAYMENT_DAY_NBR]            SMALLINT        NULL,       -- Day of month for autopay debit (1-28)
    [PAYMENT_AMOUNT_TYPE_CD]     VARCHAR(20)     NULL,       -- Scheduled Amount, Full Balance, Minimum Due
    [CUSTOM_AMOUNT_AMT]          DECIMAL(10,2)   NULL,       -- Custom dollar amount if specified
    [ENROLLMENT_CHANNEL_CD]      VARCHAR(20)     NULL,       -- Online, Phone, Paper, Agent
    [CANCELLATION_REASON_CD]     VARCHAR(30)     NULL,       -- NSF History, Customer Request, Account Closed
    [CONSECUTIVE_NSF_CNT]        SMALLINT        NOT NULL DEFAULT 0,
    [STATUS_CD]                  VARCHAR(15)     NOT NULL,   -- Active, Suspended, Cancelled
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_AUTOPAY_ENROLLMENT] PRIMARY KEY CLUSTERED ([AUTOPAY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FAE_LOAN_SK] ON [dbo].[FACT_AUTOPAY_ENROLLMENT] ([LOAN_ACCOUNT_SK]);
GO

-- ============================================================
-- FACT_PAYOFF_QUOTE
-- Payoff quote history for payoff requests
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_PAYOFF_QUOTE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_PAYOFF_QUOTE];
GO
CREATE TABLE [dbo].[FACT_PAYOFF_QUOTE] (
    [PAYOFF_QUOTE_SK]            INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [QUOTE_GENERATED_DT_SK]      INT             NOT NULL,   -- FK -> DIM_DATE
    [GOOD_THROUGH_DT_SK]         INT             NOT NULL,   -- FK -> DIM_DATE: quote expiration
    [PAYOFF_AMOUNT_AMT]          DECIMAL(12,2)   NOT NULL,   -- Total payoff amount USD
    [PRINCIPAL_BALANCE_AMT]      DECIMAL(12,2)   NOT NULL,
    [ACCRUED_INTEREST_AMT]       DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [FEES_AMT]                   DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [PER_DIEM_AMT]               DECIMAL(8,4)    NOT NULL,   -- Daily interest accrual USD
    [QUOTE_CHANNEL_CD]           VARCHAR(20)     NULL,       -- Phone, Online, IVR, Dealer, Payoff Dept
    [REQUESTED_BY_CD]            VARCHAR(20)     NULL,       -- Customer, Dealer, Insurer, Attorney
    [FULFILLED_IND]              CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FPQ_FULL] CHECK ([FULFILLED_IND] IN ('Y','N')),
    [FULFILLED_DT_SK]            INT             NULL,       -- FK -> DIM_DATE
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_PAYOFF_QUOTE] PRIMARY KEY CLUSTERED ([PAYOFF_QUOTE_SK])
);
CREATE NONCLUSTERED INDEX [IX_FPQ_LOAN_SK] ON [dbo].[FACT_PAYOFF_QUOTE] ([LOAN_ACCOUNT_SK], [QUOTE_GENERATED_DT_SK]);
GO

PRINT 'Payment fact tables created successfully.';
GO
