-- ============================================================
-- Auto Finance Analytics - Repossession Fact Tables
-- SQL Server 2019+
-- Run after: 03_fact_loan_servicing.sql
-- Domain: Repossession orders, expenses, vehicle auction
--         and final disposition
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- DIM_REPOSSESSION_STATUS
-- Repossession workflow status reference
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_REPOSSESSION_STATUS]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_REPOSSESSION_STATUS];
GO
CREATE TABLE [dbo].[DIM_REPOSSESSION_STATUS] (
    [REPOSSESSION_STATUS_SK]  INT           NOT NULL IDENTITY(1,1),
    [STATUS_CD]               VARCHAR(20)   NOT NULL,
    [STATUS_NM]               NVARCHAR(50)  NOT NULL,
    [STATUS_DESC]             NVARCHAR(500) NULL,
    [ACTIVE_IND]              CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DRS_ACTIVE]   CHECK ([ACTIVE_IND]   IN ('Y','N')),
    [TERMINAL_IND]            CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DRS_TERMINAL] CHECK ([TERMINAL_IND] IN ('Y','N')),
    [SORT_ORDER_NBR]          SMALLINT      NOT NULL DEFAULT 99,
    [CREATE_TS]               DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]               DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_REPOSSESSION_STATUS] PRIMARY KEY CLUSTERED ([REPOSSESSION_STATUS_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DRS_CD] ON [dbo].[DIM_REPOSSESSION_STATUS] ([STATUS_CD]);
GO

-- ============================================================
-- DIM_AUCTION_COMPANY
-- Auction company / remarketing partner reference
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_AUCTION_COMPANY]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_AUCTION_COMPANY];
GO
CREATE TABLE [dbo].[DIM_AUCTION_COMPANY] (
    [AUCTION_COMPANY_SK]     INT           NOT NULL IDENTITY(1,1),
    [AUCTION_COMPANY_ID]     VARCHAR(20)   NOT NULL,
    [AUCTION_COMPANY_NM]     NVARCHAR(100) NOT NULL,
    [AUCTION_TYPE_CD]        VARCHAR(20)   NULL,   -- Physical, Online, Hybrid
    [ADDRESS_LINE1_TXT]      NVARCHAR(100) NULL,
    [CITY_NM]                NVARCHAR(50)  NULL,
    [STATE_CD]               CHAR(2)       NULL,
    [ZIP_CD]                 CHAR(5)       NULL,
    [REGION_CD]              VARCHAR(20)   NULL,
    [PREFERRED_IND]          CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DAC_PREF]   CHECK ([PREFERRED_IND]   IN ('Y','N')),
    [ACTIVE_IND]             CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DAC_ACTIVE] CHECK ([ACTIVE_IND]       IN ('Y','N')),
    [CONTRACT_RATE_PCT]      DECIMAL(5,2)  NULL,
    [CREATE_TS]              DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]              DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_AUCTION_COMPANY] PRIMARY KEY CLUSTERED ([AUCTION_COMPANY_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DAC_ID] ON [dbo].[DIM_AUCTION_COMPANY] ([AUCTION_COMPANY_ID]);
GO

-- ============================================================
-- FACT_REPOSSESSION
-- One row per repossession order
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_REPOSSESSION]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_REPOSSESSION];
GO
CREATE TABLE [dbo].[FACT_REPOSSESSION] (
    [REPOSSESSION_SK]                    INT             NOT NULL IDENTITY(1,1),
    [LOAN_ACCOUNT_SK]                    INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [VEHICLE_SK]                         INT             NOT NULL,   -- FK -> DIM_VEHICLE
    [REPO_ORDER_DT_SK]                   INT             NOT NULL,   -- FK -> DIM_DATE: order issued
    [REPO_ASSIGNED_DT_SK]                INT             NULL,       -- FK -> DIM_DATE: assigned to agent
    [REPO_COMPANY_NM]                    NVARCHAR(100)   NULL,
    [REPO_AGENT_NM]                      NVARCHAR(100)   NULL,
    [REPO_TYPE_CD]                       VARCHAR(20)     NULL,       -- Voluntary, Involuntary, Mechanic Lien, Police Hold
    [REPO_STATUS_SK]                     INT             NULL,       -- FK -> DIM_REPOSSESSION_STATUS
    [VEHICLE_SECURED_DT_SK]              INT             NULL,       -- FK -> DIM_DATE
    [VEHICLE_LOCATION_CITY_NM]           NVARCHAR(50)    NULL,
    [VEHICLE_LOCATION_STATE_CD]          CHAR(2)         NULL,
    [REDEMPTION_ALLOWED_IND]             CHAR(1)         NOT NULL DEFAULT 'Y' CONSTRAINT [CK_FREP_REDEEM]   CHECK ([REDEMPTION_ALLOWED_IND]     IN ('Y','N')),
    [REDEMPTION_DEADLINE_DT_SK]          INT             NULL,       -- FK -> DIM_DATE
    [REDEEMED_DT_SK]                     INT             NULL,       -- FK -> DIM_DATE; NULL if not redeemed
    [REDEMPTION_AMOUNT_AMT]              DECIMAL(12,2)   NULL,
    [NOTICE_OF_INTENT_SENT_DT_SK]        INT             NULL,       -- FK -> DIM_DATE (state required)
    [NOTICE_OF_SALE_SENT_DT_SK]          INT             NULL,       -- FK -> DIM_DATE (state required)
    [PERSONAL_PROPERTY_INVENTORY_IND]    CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FREP_PP]       CHECK ([PERSONAL_PROPERTY_INVENTORY_IND] IN ('Y','N')),
    [PERSONAL_PROPERTY_RETURNED_DT_SK]   INT             NULL,       -- FK -> DIM_DATE
    [VEHICLE_CONDITION_AT_REPO_CD]       VARCHAR(20)     NULL,       -- Excellent, Good, Fair, Poor, Damaged
    [ODOMETER_AT_REPO_NBR]               INT             NULL,
    [KEYS_AVAILABLE_IND]                 CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FREP_KEYS]     CHECK ([KEYS_AVAILABLE_IND]            IN ('Y','N')),
    [TITLE_AVAILABLE_IND]                CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FREP_TITLE]    CHECK ([TITLE_AVAILABLE_IND]           IN ('Y','N')),
    [DAYS_PAST_DUE_AT_REPO_NBR]          SMALLINT        NOT NULL DEFAULT 0,
    [PRINCIPAL_BALANCE_AT_REPO_AMT]      DECIMAL(12,2)   NULL,
    [TOTAL_BALANCE_AT_REPO_AMT]          DECIMAL(12,2)   NULL,
    [REPO_ORDER_TO_SECURE_DAYS_NBR]      SMALLINT        NULL,       -- Cycle time: order to secured
    [SECURE_TO_SALE_DAYS_NBR]            SMALLINT        NULL,       -- Cycle time: secured to sold
    [TOTAL_REPO_CYCLE_DAYS_NBR]          SMALLINT        NULL,       -- Total days: order to final disposition
    [SKIP_IND]                           CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FREP_SKIP]     CHECK ([SKIP_IND]                      IN ('Y','N')),
    [STATE_CD]                           CHAR(2)         NULL,       -- State of repossession
    [CREATE_TS]                          DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                          DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]                   VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_REPOSSESSION] PRIMARY KEY CLUSTERED ([REPOSSESSION_SK])
);
CREATE NONCLUSTERED INDEX [IX_FREP_LOAN_SK]  ON [dbo].[FACT_REPOSSESSION] ([LOAN_ACCOUNT_SK]);
CREATE NONCLUSTERED INDEX [IX_FREP_ORDER_DT] ON [dbo].[FACT_REPOSSESSION] ([REPO_ORDER_DT_SK]);
GO

-- ============================================================
-- FACT_REPO_EXPENSE
-- Itemized repossession cost tracking
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_REPO_EXPENSE]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_REPO_EXPENSE];
GO
CREATE TABLE [dbo].[FACT_REPO_EXPENSE] (
    [REPO_EXPENSE_SK]            INT             NOT NULL IDENTITY(1,1),
    [REPOSSESSION_SK]            INT             NOT NULL,   -- FK -> FACT_REPOSSESSION
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [EXPENSE_DT_SK]              INT             NOT NULL,   -- FK -> DIM_DATE
    [EXPENSE_TYPE_CD]            VARCHAR(30)     NOT NULL,   -- Repo Fee, Storage, Transport, Recon, Keys, Locksmith, Title, Auction Fee
    [EXPENSE_AMOUNT_AMT]         DECIMAL(8,2)    NOT NULL,
    [VENDOR_NM]                  NVARCHAR(100)   NULL,
    [INVOICE_NBR]                VARCHAR(30)     NULL,
    [RECOUPABLE_IND]             CHAR(1)         NOT NULL DEFAULT 'Y' CONSTRAINT [CK_FRX_RECOUP] CHECK ([RECOUPABLE_IND] IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_REPO_EXPENSE] PRIMARY KEY CLUSTERED ([REPO_EXPENSE_SK])
);
CREATE NONCLUSTERED INDEX [IX_FRX_REPO_SK] ON [dbo].[FACT_REPO_EXPENSE] ([REPOSSESSION_SK]);
GO

-- ============================================================
-- FACT_VEHICLE_AUCTION
-- Vehicle auction and final sale disposition
-- ============================================================
IF OBJECT_ID('[dbo].[FACT_VEHICLE_AUCTION]', 'U') IS NOT NULL DROP TABLE [dbo].[FACT_VEHICLE_AUCTION];
GO
CREATE TABLE [dbo].[FACT_VEHICLE_AUCTION] (
    [VEHICLE_AUCTION_SK]         INT             NOT NULL IDENTITY(1,1),
    [REPOSSESSION_SK]            INT             NOT NULL,   -- FK -> FACT_REPOSSESSION
    [LOAN_ACCOUNT_SK]            INT             NOT NULL,   -- FK -> FACT_LOAN_ACCOUNT
    [VEHICLE_SK]                 INT             NOT NULL,   -- FK -> DIM_VEHICLE
    [AUCTION_COMPANY_SK]         INT             NULL,       -- FK -> DIM_AUCTION_COMPANY
    [TRANSPORT_TO_AUCTION_DT_SK] INT             NULL,       -- FK -> DIM_DATE
    [AUCTION_DT_SK]              INT             NULL,       -- FK -> DIM_DATE: date of auction event
    [SALE_DT_SK]                 INT             NOT NULL,   -- FK -> DIM_DATE: date sold / finalized
    [SALE_TYPE_CD]               VARCHAR(20)     NULL,       -- Auction, Private Sale, Dealer Direct, Wholesale, Redeemed
    [VEHICLE_CONDITION_AT_SALE_CD] VARCHAR(20)   NULL,       -- Excellent, Good, Fair, Poor
    [ODOMETER_AT_SALE_NBR]       INT             NULL,
    [GROSS_SALE_PRICE_AMT]       DECIMAL(10,2)   NOT NULL,   -- Gross auction / sale proceeds USD
    [AUCTION_FEES_AMT]           DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [TRANSPORTATION_COST_AMT]    DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [RECONDITIONING_COST_AMT]    DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [STORAGE_COST_AMT]           DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [OTHER_EXPENSE_AMT]          DECIMAL(8,2)    NOT NULL DEFAULT 0,
    [NET_SALE_PROCEEDS_AMT]      AS ([GROSS_SALE_PRICE_AMT]
                                     - [AUCTION_FEES_AMT]
                                     - [TRANSPORTATION_COST_AMT]
                                     - [RECONDITIONING_COST_AMT]
                                     - [STORAGE_COST_AMT]
                                     - [OTHER_EXPENSE_AMT]) PERSISTED,
    [BOOK_VALUE_AT_SALE_AMT]     DECIMAL(10,2)   NULL,       -- NADA/KBB value at time of sale USD
    [LOAN_BALANCE_AT_SALE_AMT]   DECIMAL(12,2)   NULL,       -- Loan balance at time of sale USD
    [DEFICIENCY_BALANCE_AMT]     DECIMAL(12,2)   NULL,       -- Loan balance - net proceeds (may be negative = surplus)
    [SURPLUS_AMT]                DECIMAL(10,2)   NOT NULL DEFAULT 0, -- Amount owed to borrower if > 0
    [REDEMPTION_OCCURRED_IND]    CHAR(1)         NOT NULL DEFAULT 'N' CONSTRAINT [CK_FVA_REDEEM] CHECK ([REDEMPTION_OCCURRED_IND] IN ('Y','N')),
    [SOLD_TO_NM]                 NVARCHAR(100)   NULL,       -- Buyer name for private sales
    [NADA_VALUE_AT_SALE_AMT]     DECIMAL(10,2)   NULL,
    [SALE_TO_NADA_PCT]           DECIMAL(5,2)    NULL,       -- Gross sale / NADA value (%)
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_FACT_VEHICLE_AUCTION] PRIMARY KEY CLUSTERED ([VEHICLE_AUCTION_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_FVA_REPO_SK]  ON [dbo].[FACT_VEHICLE_AUCTION] ([REPOSSESSION_SK]); -- One sale per repo
CREATE NONCLUSTERED INDEX [IX_FVA_LOAN_SK]         ON [dbo].[FACT_VEHICLE_AUCTION] ([LOAN_ACCOUNT_SK]);
CREATE NONCLUSTERED INDEX [IX_FVA_SALE_DT]         ON [dbo].[FACT_VEHICLE_AUCTION] ([SALE_DT_SK]);
GO

PRINT 'Repossession fact tables created successfully.';
GO
