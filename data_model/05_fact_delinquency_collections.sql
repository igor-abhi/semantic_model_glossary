-- ============================================================
-- Auto Finance Analytics - Delinquency & Collections Fact Tables
-- SQL Server 2019+
-- Run after: 03_fact_loan_servicing.sql
-- Domain: Delinquency snapshots, collection queues, agent
--         activity, promises to pay, loss mitigation, skip trace
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- DIM_COLLECTION_QUEUE
-- Collection queue definitions (placed here with its domain)
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_COLLECTION_QUEUE]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_COLLECTION_QUEUE];
GO
CREATE TABLE [dbo].[DIM_COLLECTION_QUEUE] (
    [COLLECTION_QUEUE_SK]    INT           NOT NULL IDENTITY(1,1),
    [QUEUE_CD]               VARCHAR(20)   NOT NULL,
    [QUEUE_NM]               NVARCHAR(50)  NOT NULL,
    [QUEUE_CATEGORY_CD]      VARCHAR(30)   NULL,   -- Early Stage, Late Stage, Recovery, Skip, BK, Legal, Military
    [DPD_RANGE_FROM_NBR]     SMALLINT      NULL,
    [DPD_RANGE_TO_NBR]       SMALLINT      NULL,
    [QUEUE_PRIORITY_NBR]     SMALLINT      NULL,
    [DIALER_QUEUE_IND]       CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DCQ_DIAL]   CHECK ([DIALER_QUEUE_IND] IN ('Y','N')),
    [ACTIVE_IND]             CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DCQ_ACTIVE] CHECK ([ACTIVE_IND]       IN ('Y','N')),
    [CREATE_TS]              DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]              DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_COLLECTION_QUEUE] PRIMARY KEY CLUSTERED ([COLLECTION_QUEUE_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DCQ_CD] ON [dbo].[DIM_COLLECTION_QUEUE] ([QUEUE_CD]);
GO

-- ============================================================
-- FACT_DELINQUENCY
-- Monthly (or daily) delinquency snapshot per loan
-- Use month-end snapshots for portfolio delinquency reporting
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_DELINQUENCY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_DELINQUENCY];
GO
CREATE TABLE [dbo].[FACT_DELINQUENCY] (
    [DELINQUENCY_SK]             INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [SNAPSHOT_DT_SK]             INT             NOT NULL,   -- FK -> DIM_DATE
    [LOAN_STATUS_SK]             INT             NOT NULL,   -- FK -> DIM_LOAN_STATUS
    [DAYS_PAST_DUE_NBR]          SMALLINT        NOT NULL DEFAULT 0,
    [DPD_BUCKET_CD]              VARCHAR(10)     NOT NULL,   -- Current, 1-29, 30-59, 60-89, 90-119, 120+, CO
    [CONTRACTUAL_BUCKET_CD]      VARCHAR(10)     NULL,       -- 0, 1, 2, 3, 4+ (missed payments)
    [PAYMENTS_PAST_DUE_CNT]      SMALLINT        NOT NULL DEFAULT 0,
    [PAST_DUE_AMOUNT_AMT]        DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [PRINCIPAL_BALANCE_AMT]      DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [TOTAL_BALANCE_AMT]          DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [COLLECTION_QUEUE_SK]        INT             NULL,       -- FK -> DIM_COLLECTION_QUEUE
    [ASSIGNED_COLLECTOR_SK]      INT             NULL,       -- FK -> DIM_EMPLOYEE
    [ACTIVE_PTP_IND]             CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FD_PTP]       CHECK ([ACTIVE_PTP_IND]         IN ('Y','N')),
    [ACTIVE_MODIFICATION_IND]    CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FD_MOD]       CHECK ([ACTIVE_MODIFICATION_IND] IN ('Y','N')),
    [BANKRUPTCY_IND]             CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FD_BK]        CHECK ([BANKRUPTCY_IND]          IN ('Y','N')),
    [REPOSSESSION_IND]           CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FD_REPO]      CHECK ([REPOSSESSION_IND]         IN ('Y','N')),
    [SKIP_IND]                   CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FD_SKIP]      CHECK ([SKIP_IND]                 IN ('Y','N')),
    [MILITARY_SCRA_IND]          CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FD_SCRA]      CHECK ([MILITARY_SCRA_IND]        IN ('Y','N')),
    [NATURAL_DISASTER_IND]       CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FD_NATDIS]    CHECK ([NATURAL_DISASTER_IND]     IN ('Y','N')),
    [MONTHS_ON_BOOK_NBR]         SMALLINT        NULL,
    [VINTAGE_MONTH_YYYYMM]       INT             NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_DELINQUENCY] PRIMARY KEY CLUSTERED ([DELINQUENCY_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FDQ_LOAN_DT]       ON [dbo].[FACT_DELINQUENCY] ([LOAN_ACCOUNT_SK], [SNAPSHOT_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FDQ_SNAPSHOT_DT]          ON [dbo].[FACT_DELINQUENCY] ([SNAPSHOT_DT_SK], [DPD_BUCKET_CD]) INCLUDE ([LOAN_ACCOUNT_SK],[PRINCIPAL_BALANCE_AMT]);
CREATE NONCLUSTERED INDEX [IX_FDQ_DPD]                  ON [dbo].[FACT_DELINQUENCY] ([DAYS_PAST_DUE_NBR]) WHERE [DAYS_PAST_DUE_NBR] > 0;
GO

-- ============================================================
-- FACT_COLLECTION_ACTIVITY
-- One row per collection contact or action
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_COLLECTION_ACTIVITY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_COLLECTION_ACTIVITY];
GO
CREATE TABLE [dbo].[FACT_COLLECTION_ACTIVITY] (
    [COLLECTION_ACTIVITY_SK]     INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [ACTIVITY_DT_SK]             INT             NOT NULL,   -- FK -> DIM_DATE
    [ACTIVITY_TIME_TM]           TIME(0)         NULL,       -- Time of contact (for FDCPA compliance)
    [COLLECTOR_EMPLOYEE_SK]      INT             NULL,       -- FK -> DIM_EMPLOYEE
    [COLLECTION_QUEUE_SK]        INT             NULL,       -- FK -> DIM_COLLECTION_QUEUE
    [ACTIVITY_TYPE_CD]           VARCHAR(20)     NOT NULL,   -- Call Outbound, Call Inbound, SMS, Email, Letter, Field Visit, Skip Trace
    [CONTACT_RESULT_CD]          VARCHAR(20)     NULL,       -- Right Party Contact, Wrong Party, No Answer, Voicemail, Busy, Disconnected
    [DISPOSITION_CD]             VARCHAR(30)     NULL,       -- PTP, Refused, Hardship, BK Notice, Dispute, Fraud, Account Review
    [CONTACT_PARTY_CD]           VARCHAR(20)     NULL,       -- Borrower, Co-Borrower, Reference, Employer, Attorney
    [CALL_DURATION_SECONDS_NBR]  INT             NULL,
    [NOTES_TXT]                  NVARCHAR(2000)  NULL,
    [DAYS_PAST_DUE_NBR]          SMALLINT        NULL,
    [PAST_DUE_AMT]               DECIMAL(10,2)   NULL,
    [PROMISE_TO_PAY_SK]          INT             NULL,       -- FK -> FACT_PROMISE_TO_PAY (if PTP created)
    [DIALER_CAMPAIGN_CD]         VARCHAR(30)     NULL,
    [CALL_SESSION_ID]            VARCHAR(50)     NULL,
    [LETTER_TEMPLATE_CD]         VARCHAR(30)     NULL,
    [EMAIL_TEMPLATE_CD]          VARCHAR(30)     NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_COLLECTION_ACTIVITY] PRIMARY KEY CLUSTERED ([COLLECTION_ACTIVITY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FCA_LOAN_DT]       ON [dbo].[FACT_COLLECTION_ACTIVITY] ([LOAN_ACCOUNT_SK], [ACTIVITY_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FCA_COLLECTOR_DT]  ON [dbo].[FACT_COLLECTION_ACTIVITY] ([COLLECTOR_EMPLOYEE_SK], [ACTIVITY_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FCA_TYPE_DT]       ON [dbo].[FACT_COLLECTION_ACTIVITY] ([ACTIVITY_TYPE_CD], [ACTIVITY_DT_SK]);
GO

-- ============================================================
-- FACT_PROMISE_TO_PAY
-- One row per PTP arrangement
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_PROMISE_TO_PAY]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_PROMISE_TO_PAY];
GO
CREATE TABLE [dbo].[FACT_PROMISE_TO_PAY] (
    [PROMISE_TO_PAY_SK]          INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [COLLECTION_ACTIVITY_SK]     INT             NULL,       -- FK -> FACT_COLLECTION_ACTIVITY
    [COLLECTOR_EMPLOYEE_SK]      INT             NULL,       -- FK -> DIM_EMPLOYEE
    [PTP_CREATED_DT_SK]          INT             NOT NULL,   -- FK -> DIM_DATE
    [PROMISE_DT_SK]              INT             NOT NULL,   -- FK -> DIM_DATE: date customer promised to pay
    [PROMISE_AMOUNT_AMT]         DECIMAL(10,2)   NOT NULL,   -- Total promise amount USD
    [PTP_TYPE_CD]                VARCHAR(20)     NULL,       -- Full Cure, Partial, Multi-Part
    [INSTALLMENT_1_DT_SK]        INT             NULL,       -- FK -> DIM_DATE
    [INSTALLMENT_1_AMT]          DECIMAL(10,2)   NULL,
    [INSTALLMENT_2_DT_SK]        INT             NULL,
    [INSTALLMENT_2_AMT]          DECIMAL(10,2)   NULL,
    [INSTALLMENT_3_DT_SK]        INT             NULL,
    [INSTALLMENT_3_AMT]          DECIMAL(10,2)   NULL,
    [PTP_STATUS_CD]              VARCHAR(20)     NOT NULL,   -- Pending, Kept, Broken, Partial, Expired
    [PTP_OUTCOME_DT_SK]          INT             NULL,       -- FK -> DIM_DATE: date outcome determined
    [AMOUNT_RECEIVED_AMT]        DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [PAYMENT_SK]                 INT             NULL,       -- FK -> FACT_PAYMENT
    [BROKEN_REASON_CD]           VARCHAR(30)     NULL,
    [PTP_SEQUENCE_NBR]           SMALLINT        NOT NULL DEFAULT 1, -- How many PTPs on this account
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_PROMISE_TO_PAY] PRIMARY KEY CLUSTERED ([PROMISE_TO_PAY_SK])
);
CREATE NONCLUSTERED INDEX [IX_FPTP_LOAN_DT]  ON [dbo].[FACT_PROMISE_TO_PAY] ([LOAN_ACCOUNT_SK], [PTP_CREATED_DT_SK]);
CREATE NONCLUSTERED INDEX [IX_FPTP_STATUS]   ON [dbo].[FACT_PROMISE_TO_PAY] ([PTP_STATUS_CD], [PROMISE_DT_SK]);
GO

-- ============================================================
-- FACT_LOSS_MITIGATION
-- Deferments, extensions, modifications, forbearance
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_LOSS_MITIGATION]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_LOSS_MITIGATION];
GO
CREATE TABLE [dbo].[FACT_LOSS_MITIGATION] (
    [LOSS_MITIGATION_SK]         INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [ARRANGEMENT_TYPE_CD]        VARCHAR(20)     NOT NULL,   -- Deferral, Extension, Rate Reduction, Term Extension, Forbearance, Modification
    [REQUEST_DT_SK]              INT             NOT NULL,   -- FK -> DIM_DATE
    [APPROVED_DT_SK]             INT             NULL,       -- FK -> DIM_DATE
    [EFFECTIVE_DT_SK]            INT             NULL,       -- FK -> DIM_DATE
    [EXPIRATION_DT_SK]           INT             NULL,       -- FK -> DIM_DATE
    [APPROVED_BY_EMPLOYEE_SK]    INT             NULL,       -- FK -> DIM_EMPLOYEE
    [MONTHS_DEFERRED_NBR]        SMALLINT        NULL,
    [ORIGINAL_RATE_PCT]          DECIMAL(7,4)    NULL,
    [NEW_RATE_PCT]               DECIMAL(7,4)    NULL,
    [ORIGINAL_PAYMENT_AMT]       DECIMAL(10,2)   NULL,
    [NEW_PAYMENT_AMT]            DECIMAL(10,2)   NULL,
    [ORIGINAL_MATURITY_DT_SK]    INT             NULL,       -- FK -> DIM_DATE
    [NEW_MATURITY_DT_SK]         INT             NULL,       -- FK -> DIM_DATE
    [HARDSHIP_REASON_CD]         VARCHAR(30)     NULL,       -- Job Loss, Medical, Divorce, Military, Natural Disaster
    [ARRANGEMENT_STATUS_CD]      VARCHAR(20)     NOT NULL,   -- Active, Completed, Defaulted, Cancelled
    [ARRANGEMENT_SEQUENCE_NBR]   SMALLINT        NOT NULL DEFAULT 1,
    [PRINCIPAL_FORGIVEN_AMT]     DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [INTEREST_FORGIVEN_AMT]      DECIMAL(10,2)   NOT NULL DEFAULT 0,
    [FEES_FORGIVEN_AMT]          DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [COSIGNED_BY_CUSTOMER_IND]   CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FLM_SIGN] CHECK ([COSIGNED_BY_CUSTOMER_IND] IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_LOSS_MITIGATION] PRIMARY KEY CLUSTERED ([LOSS_MITIGATION_SK])
);
CREATE NONCLUSTERED INDEX [IX_FLM_LOAN_DT] ON [dbo].[FACT_LOSS_MITIGATION] ([LOAN_ACCOUNT_SK], [REQUEST_DT_SK]);
GO

-- ============================================================
-- FACT_SKIP_TRACE
-- Skip tracing activity to locate unreachable borrowers
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_SKIP_TRACE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_SKIP_TRACE];
GO
CREATE TABLE [dbo].[FACT_SKIP_TRACE] (
    [SKIP_TRACE_SK]              INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [CUSTOMER_SK]                INT             NOT NULL,   -- FK -> DIM_CUSTOMER
    [TRACE_DT_SK]                INT             NOT NULL,   -- FK -> DIM_DATE
    [TRACE_TYPE_CD]              VARCHAR(20)     NULL,       -- Internal, LexisNexis, TransUnion TLO, Investigator
    [TRACE_RESULT_CD]            VARCHAR(20)     NULL,       -- Located, Not Found, Deceased, Incarcerated
    [NEW_ADDRESS_FOUND_IND]      CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FST_ADDR] CHECK ([NEW_ADDRESS_FOUND_IND]  IN ('Y','N')),
    [NEW_PHONE_FOUND_IND]        CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FST_PHONE] CHECK ([NEW_PHONE_FOUND_IND]   IN ('Y','N')),
    [NEW_EMPLOYER_FOUND_IND]     CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FST_EMP]  CHECK ([NEW_EMPLOYER_FOUND_IND] IN ('Y','N')),
    [COST_AMT]                   DECIMAL(6,2)    NULL,
    [ASSIGNED_COLLECTOR_SK]      INT             NULL,       -- FK -> DIM_EMPLOYEE
    [DAYS_SKIPPED_NBR]           INT             NULL,
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_SKIP_TRACE] PRIMARY KEY CLUSTERED ([SKIP_TRACE_SK])
);
CREATE NONCLUSTERED INDEX [IX_FST_LOAN_SK] ON [dbo].[FACT_SKIP_TRACE] ([LOAN_ACCOUNT_SK], [TRACE_DT_SK]);
GO

PRINT 'Delinquency and Collections fact tables created successfully.';
GO
