-- ============================================================
-- Auto Finance Analytics - Dimension Tables
-- SQL Server 2019+
-- Run after: 00_create_database.sql
-- ============================================================

USE [AutoFinanceDB];
GO

-- ============================================================
-- DIM_DATE
-- Calendar and fiscal date dimension
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_DATE]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_DATE];
GO
CREATE TABLE [dbo].[DIM_DATE] (
    [DATE_SK]                 INT           NOT NULL,   -- Surrogate key in YYYYMMDD format (e.g. 20240131)
    [FULL_DATE]               DATE          NOT NULL,   -- Calendar date
    [DAY_OF_WEEK_NBR]         SMALLINT      NOT NULL,   -- 1=Sunday, 7=Saturday
    [DAY_OF_WEEK_NM]          VARCHAR(9)    NOT NULL,   -- 'Monday', 'Tuesday', etc.
    [DAY_OF_MONTH_NBR]        SMALLINT      NOT NULL,   -- 1-31
    [DAY_OF_YEAR_NBR]         SMALLINT      NOT NULL,   -- 1-366
    [WEEK_OF_YEAR_NBR]        SMALLINT      NOT NULL,   -- ISO week number
    [CALENDAR_MONTH_NBR]      SMALLINT      NOT NULL,   -- 1-12
    [CALENDAR_MONTH_NM]       VARCHAR(9)    NOT NULL,   -- 'January', 'February', etc.
    [CALENDAR_MONTH_SHORT_NM] VARCHAR(3)    NOT NULL,   -- 'Jan', 'Feb', etc.
    [CALENDAR_QTR_NBR]        SMALLINT      NOT NULL,   -- 1-4
    [CALENDAR_QTR_NM]         VARCHAR(7)    NOT NULL,   -- 'Q1 2024', etc.
    [CALENDAR_YEAR_NBR]       SMALLINT      NOT NULL,   -- 2000-2099
    [MONTH_END_IND]           CHAR(1)       NOT NULL CONSTRAINT [CK_DIM_DATE_MONTH_END]  CHECK ([MONTH_END_IND]  IN ('Y','N')),
    [QTR_END_IND]             CHAR(1)       NOT NULL CONSTRAINT [CK_DIM_DATE_QTR_END]    CHECK ([QTR_END_IND]    IN ('Y','N')),
    [YEAR_END_IND]            CHAR(1)       NOT NULL CONSTRAINT [CK_DIM_DATE_YEAR_END]   CHECK ([YEAR_END_IND]   IN ('Y','N')),
    [BUSINESS_DAY_IND]        CHAR(1)       NOT NULL CONSTRAINT [CK_DIM_DATE_BUS_DAY]    CHECK ([BUSINESS_DAY_IND] IN ('Y','N')),
    [HOLIDAY_NM]              VARCHAR(50)   NULL,       -- Federal holiday name, NULL if not a holiday
    [FISCAL_MONTH_NBR]        SMALLINT      NOT NULL,   -- Company fiscal month (1-12)
    [FISCAL_QTR_NBR]          SMALLINT      NOT NULL,   -- Company fiscal quarter (1-4)
    [FISCAL_YEAR_NBR]         SMALLINT      NOT NULL,   -- Company fiscal year
    [RELATIVE_MONTH_NBR]      INT           NOT NULL,   -- 0=current month, -1=prior month
    CONSTRAINT [PK_DIM_DATE] PRIMARY KEY CLUSTERED ([DATE_SK])
);
GO

-- ============================================================
-- DIM_CUSTOMER
-- Borrower and co-borrower master (SCD Type 2)
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_CUSTOMER]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_CUSTOMER];
GO
CREATE TABLE [dbo].[DIM_CUSTOMER] (
    [CUSTOMER_SK]                INT             NOT NULL IDENTITY(1,1),
    [CUSTOMER_ID]                VARCHAR(20)     NOT NULL,   -- Natural key from source system
    [SSN_LAST4]                  CHAR(4)         NULL,       -- Last 4 digits only (masked)
    [SSN_HASH]                   VARCHAR(64)     NULL,       -- SHA-256 of full SSN for dedup
    [FIRST_NM]                   NVARCHAR(50)    NOT NULL,
    [MIDDLE_NM]                  NVARCHAR(50)    NULL,
    [LAST_NM]                    NVARCHAR(50)    NOT NULL,
    [SUFFIX_CD]                  VARCHAR(5)      NULL,       -- Jr, Sr, III, etc.
    [BIRTH_DT]                   DATE            NULL,
    [AGE_AT_APPLICATION_NBR]     SMALLINT        NULL,       -- Age (years) at first auto application
    [GENDER_CD]                  CHAR(1)         NULL CONSTRAINT [CK_DIM_CUST_GENDER] CHECK ([GENDER_CD] IN ('M','F','U','X')),
    [MARITAL_STATUS_CD]          VARCHAR(10)     NULL,       -- Single, Married, Divorced, Separated, Widowed
    [EMAIL_ADDR]                 NVARCHAR(100)   NULL,
    [PHONE_HOME_NBR]             VARCHAR(15)     NULL,
    [PHONE_CELL_NBR]             VARCHAR(15)     NULL,
    [PHONE_WORK_NBR]             VARCHAR(15)     NULL,
    [ADDRESS_LINE1_TXT]          NVARCHAR(100)   NULL,
    [ADDRESS_LINE2_TXT]          NVARCHAR(50)    NULL,
    [CITY_NM]                    NVARCHAR(50)    NULL,
    [STATE_CD]                   CHAR(2)         NULL,
    [ZIP_CD]                     CHAR(5)         NULL,
    [ZIP4_CD]                    CHAR(4)         NULL,
    [COUNTY_NM]                  NVARCHAR(50)    NULL,
    [HOUSING_STATUS_CD]          VARCHAR(15)     NULL,       -- Own, Rent, Other, Living with Family
    [HOUSING_PAYMENT_AMT]        DECIMAL(10,2)   NULL,       -- Monthly housing payment in USD
    [HOUSING_MONTHS_NBR]         INT             NULL,       -- Months at current address
    [EMPLOYER_NM]                NVARCHAR(100)   NULL,
    [EMPLOYMENT_STATUS_CD]       VARCHAR(20)     NULL,       -- Full-Time, Part-Time, Self-Employed, Retired, Unemployed
    [INCOME_STATED_AMT]          DECIMAL(10,2)   NULL,       -- Stated monthly gross income USD
    [INCOME_VERIFIED_AMT]        DECIMAL(10,2)   NULL,       -- Verified monthly gross income USD
    [INCOME_VERIFICATION_CD]     VARCHAR(20)     NULL,       -- Paystub, Tax Return, Bank Statement, Stated
    [EMPLOYMENT_MONTHS_NBR]      INT             NULL,       -- Months at current employer
    [EFF_DT]                     DATE            NOT NULL,   -- SCD Type 2 effective date
    [EXP_DT]                     DATE            NULL,       -- SCD Type 2 expiration date; NULL = current
    [CURR_IND]                   CHAR(1)         NOT NULL CONSTRAINT [CK_DIM_CUST_CURR] CHECK ([CURR_IND] IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)    NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_DIM_CUSTOMER] PRIMARY KEY CLUSTERED ([CUSTOMER_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_CUSTOMER_ID_EFF] ON [dbo].[DIM_CUSTOMER] ([CUSTOMER_ID], [EFF_DT]);
CREATE NONCLUSTERED INDEX [IX_DIM_CUSTOMER_SSN_HASH]   ON [dbo].[DIM_CUSTOMER] ([SSN_HASH]) WHERE [SSN_HASH] IS NOT NULL;
CREATE NONCLUSTERED INDEX [IX_DIM_CUSTOMER_CURR]       ON [dbo].[DIM_CUSTOMER] ([CUSTOMER_ID]) INCLUDE ([CUSTOMER_SK]) WHERE [CURR_IND] = 'Y';
GO

-- ============================================================
-- DIM_VEHICLE
-- Vehicle / collateral master
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_VEHICLE]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_VEHICLE];
GO
CREATE TABLE [dbo].[DIM_VEHICLE] (
    [VEHICLE_SK]                         INT           NOT NULL IDENTITY(1,1),
    [VIN]                                CHAR(17)      NOT NULL,   -- NHTSA 17-character VIN
    [VEHICLE_YEAR_NBR]                   SMALLINT      NOT NULL,   -- Model year
    [MAKE_NM]                            VARCHAR(50)   NOT NULL,   -- Ford, Toyota, Honda, etc.
    [MODEL_NM]                           VARCHAR(50)   NOT NULL,   -- F-150, Camry, Civic, etc.
    [TRIM_NM]                            VARCHAR(50)   NULL,       -- XLT, LE, EX, etc.
    [BODY_STYLE_CD]                      VARCHAR(20)   NULL,       -- Sedan, SUV, Truck, Coupe, Convertible, Van, Wagon
    [FUEL_TYPE_CD]                       VARCHAR(15)   NULL,       -- Gasoline, Diesel, Hybrid, Electric, Plug-in Hybrid
    [TRANSMISSION_CD]                    VARCHAR(10)   NULL,       -- Automatic, Manual, CVT
    [ENGINE_DESC]                        VARCHAR(50)   NULL,       -- 3.5L V6 EcoBoost, 2.0L I4, etc.
    [DRIVETRAIN_CD]                      VARCHAR(5)    NULL,       -- FWD, RWD, AWD, 4WD
    [COLOR_EXTERIOR_NM]                  VARCHAR(30)   NULL,
    [COLOR_INTERIOR_NM]                  VARCHAR(30)   NULL,
    [ODOMETER_AT_ORIGINATION_NBR]        INT           NULL,       -- Miles at loan origination
    [VEHICLE_CONDITION_CD]               VARCHAR(5)    NULL CONSTRAINT [CK_DIM_VEH_COND] CHECK ([VEHICLE_CONDITION_CD] IN ('New','Used','CPO')),
    [VEHICLE_AGE_AT_ORIGINATION_NBR]     SMALLINT      NULL,       -- Vehicle age in years at origination
    [MSRP_AMT]                           DECIMAL(10,2) NULL,       -- Manufacturer Suggested Retail Price USD
    [INVOICE_AMT]                        DECIMAL(10,2) NULL,       -- Dealer invoice price USD
    [NADA_RETAIL_AMT]                    DECIMAL(10,2) NULL,       -- NADA retail book value at origination USD
    [NADA_TRADE_AMT]                     DECIMAL(10,2) NULL,       -- NADA trade-in value USD
    [KBB_RETAIL_AMT]                     DECIMAL(10,2) NULL,       -- Kelley Blue Book retail USD
    [KBB_TRADE_AMT]                      DECIMAL(10,2) NULL,       -- Kelley Blue Book trade-in USD
    [BLACKBOOK_AMT]                      DECIMAL(10,2) NULL,       -- Black Book wholesale value USD
    [VEHICLE_TYPE_CD]                    VARCHAR(15)   NULL,       -- Passenger Car, Light Truck, Motorcycle, RV, Marine
    [LUXURY_IND]                         CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_VEH_LUXURY] CHECK ([LUXURY_IND] IN ('Y','N')),
    [ELECTRIC_RANGE_MILES_NBR]           SMALLINT      NULL,       -- EV/PHEV only
    [CREATE_TS]                          DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                          DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]                   VARCHAR(20)   NOT NULL,
    CONSTRAINT [PK_DIM_VEHICLE] PRIMARY KEY CLUSTERED ([VEHICLE_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_VEHICLE_VIN] ON [dbo].[DIM_VEHICLE] ([VIN]);
GO

-- ============================================================
-- DIM_DEALER
-- Dealership / origination partner master (SCD Type 2)
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_DEALER]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_DEALER];
GO
CREATE TABLE [dbo].[DIM_DEALER] (
    [DEALER_SK]                  INT           NOT NULL IDENTITY(1,1),
    [DEALER_ID]                  VARCHAR(20)   NOT NULL,   -- Source system dealer identifier
    [DEALER_NM]                  NVARCHAR(100) NOT NULL,   -- Legal dealership name
    [DBA_NM]                     NVARCHAR(100) NULL,       -- Doing Business As name
    [DEALER_NUMBER]              VARCHAR(15)   NULL,       -- Lender-assigned dealer number
    [DEALER_GROUP_NM]            NVARCHAR(100) NULL,       -- Parent dealer group (e.g., AutoNation, Sonic)
    [CHANNEL_CD]                 VARCHAR(20)   NULL,       -- Franchise, Independent, Captive, Online, Direct
    [DEALER_TYPE_CD]             VARCHAR(20)   NULL,       -- New, Used, New & Used
    [ADDRESS_LINE1_TXT]          NVARCHAR(100) NULL,
    [CITY_NM]                    NVARCHAR(50)  NULL,
    [STATE_CD]                   CHAR(2)       NULL,
    [ZIP_CD]                     CHAR(5)       NULL,
    [REGION_CD]                  VARCHAR(20)   NULL,       -- Lender sales region
    [DISTRICT_CD]                VARCHAR(20)   NULL,       -- Lender sales district
    [TERRITORY_CD]               VARCHAR(20)   NULL,       -- Lender sales territory
    [DEALER_STATUS_CD]           VARCHAR(15)   NULL,       -- Active, Inactive, Suspended, Terminated
    [DEALER_TIER_CD]             VARCHAR(10)   NULL,       -- Preferred, Standard, Probation
    [RELATIONSHIP_START_DT]      DATE          NULL,       -- Date dealer relationship began
    [RELATIONSHIP_END_DT]        DATE          NULL,       -- Date relationship ended; NULL if active
    [OEM_CD]                     VARCHAR(20)   NULL,       -- Primary OEM affiliation (Ford, GM, Toyota...)
    [FLOORPLAN_LENDER_NM]        NVARCHAR(50)  NULL,       -- Floor plan/inventory lender
    [DEALER_PRINCIPAL_NM]        NVARCHAR(100) NULL,       -- Primary contact or dealer principal
    [PHONE_NBR]                  VARCHAR(15)   NULL,
    [EFF_DT]                     DATE          NOT NULL,
    [EXP_DT]                     DATE          NULL,
    [CURR_IND]                   CHAR(1)       NOT NULL CONSTRAINT [CK_DIM_DEALER_CURR] CHECK ([CURR_IND] IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [SOURCE_SYSTEM_CD]           VARCHAR(20)   NOT NULL,
    CONSTRAINT [PK_DIM_DEALER] PRIMARY KEY CLUSTERED ([DEALER_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_DEALER_ID_EFF] ON [dbo].[DIM_DEALER] ([DEALER_ID], [EFF_DT]);
CREATE NONCLUSTERED INDEX [IX_DIM_DEALER_CURR] ON [dbo].[DIM_DEALER] ([DEALER_ID]) INCLUDE ([DEALER_SK]) WHERE [CURR_IND] = 'Y';
GO

-- ============================================================
-- DIM_PRODUCT
-- Loan product type definitions
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_PRODUCT]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_PRODUCT];
GO
CREATE TABLE [dbo].[DIM_PRODUCT] (
    [PRODUCT_SK]                 INT            NOT NULL IDENTITY(1,1),
    [PRODUCT_CD]                 VARCHAR(20)    NOT NULL,   -- Product code (unique)
    [PRODUCT_NM]                 NVARCHAR(100)  NOT NULL,   -- Full product name
    [PRODUCT_CATEGORY_CD]        VARCHAR(30)    NULL,       -- Retail, Lease, Balloon, Fleet, Commercial
    [VEHICLE_CONDITION_CD]       VARCHAR(5)     NULL,       -- New, Used, CPO
    [RATE_TYPE_CD]               VARCHAR(10)    NULL,       -- Fixed, Variable, Step
    [COLLATERAL_TYPE_CD]         VARCHAR(20)    NULL,       -- Auto, Truck, Motorcycle, RV, Marine, ATV
    [MAX_LTV_PCT]                DECIMAL(5,2)   NULL,       -- Maximum LTV allowed (%)
    [MAX_TERM_MONTHS_NBR]        SMALLINT       NULL,       -- Maximum loan term in months
    [MIN_TERM_MONTHS_NBR]        SMALLINT       NULL,       -- Minimum loan term in months
    [MIN_LOAN_AMT]               DECIMAL(10,2)  NULL,       -- Minimum loan amount USD
    [MAX_LOAN_AMT]               DECIMAL(10,2)  NULL,       -- Maximum loan amount USD
    [MAX_VEHICLE_AGE_YEARS_NBR]  SMALLINT       NULL,       -- Max vehicle age at origination
    [MAX_MILEAGE_NBR]            INT            NULL,       -- Maximum odometer miles allowed
    [PREPAYMENT_PENALTY_IND]     CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_PROD_PREPAY] CHECK ([PREPAYMENT_PENALTY_IND] IN ('Y','N')),
    [SUBPRIME_IND]               CHAR(1)        NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_PROD_SUBPRIME] CHECK ([SUBPRIME_IND] IN ('Y','N')),
    [PROGRAM_CD]                 VARCHAR(30)    NULL,       -- Special program (OEM subvented, employee, etc.)
    [ACTIVE_IND]                 CHAR(1)        NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIM_PROD_ACTIVE] CHECK ([ACTIVE_IND] IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_PRODUCT] PRIMARY KEY CLUSTERED ([PRODUCT_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_PRODUCT_CD] ON [dbo].[DIM_PRODUCT] ([PRODUCT_CD]);
GO

-- ============================================================
-- DIM_CREDIT_TIER
-- Internal credit risk tier classification
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_CREDIT_TIER]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_CREDIT_TIER];
GO
CREATE TABLE [dbo].[DIM_CREDIT_TIER] (
    [CREDIT_TIER_SK]             INT            NOT NULL IDENTITY(1,1),
    [CREDIT_TIER_CD]             VARCHAR(10)    NOT NULL,   -- A+, A, B, C, D, E, F
    [CREDIT_TIER_NM]             NVARCHAR(50)   NOT NULL,   -- Display name
    [CREDIT_TIER_DESC]           NVARCHAR(500)  NULL,       -- Full description
    [FICO_SCORE_MIN_NBR]         SMALLINT       NULL,       -- Minimum FICO score for this tier
    [FICO_SCORE_MAX_NBR]         SMALLINT       NULL,       -- Maximum FICO score for this tier
    [RISK_CATEGORY_CD]           VARCHAR(20)    NULL,       -- Super Prime, Prime, Near-Prime, Subprime, Deep Subprime
    [EXPECTED_LOSS_RATE_PCT]     DECIMAL(5,3)   NULL,       -- Historical expected net loss rate (%)
    [MAX_LTV_PCT]                DECIMAL(5,2)   NULL,       -- Max LTV allowed for this tier
    [MAX_PTI_PCT]                DECIMAL(5,2)   NULL,       -- Max payment-to-income allowed
    [MAX_DTI_PCT]                DECIMAL(5,2)   NULL,       -- Max debt-to-income allowed
    [SORT_ORDER_NBR]             SMALLINT       NOT NULL DEFAULT 99,
    [ACTIVE_IND]                 CHAR(1)        NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIM_CT_ACTIVE] CHECK ([ACTIVE_IND] IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)   NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_CREDIT_TIER] PRIMARY KEY CLUSTERED ([CREDIT_TIER_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_CREDIT_TIER_CD] ON [dbo].[DIM_CREDIT_TIER] ([CREDIT_TIER_CD]);
GO

-- ============================================================
-- DIM_GEOGRAPHY
-- State-level geographic reference with regulatory attributes
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_GEOGRAPHY]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_GEOGRAPHY];
GO
CREATE TABLE [dbo].[DIM_GEOGRAPHY] (
    [GEOGRAPHY_SK]                   INT           NOT NULL IDENTITY(1,1),
    [STATE_CD]                       CHAR(2)       NOT NULL,   -- USPS two-letter state code
    [STATE_NM]                       VARCHAR(30)   NOT NULL,   -- Full state name
    [REGION_CD]                      VARCHAR(20)   NULL,       -- Northeast, Southeast, Midwest, Southwest, West
    [REGION_NM]                      VARCHAR(30)   NULL,
    [DIVISION_CD]                    VARCHAR(20)   NULL,       -- Census division
    [DIVISION_NM]                    VARCHAR(50)   NULL,
    [TIME_ZONE_CD]                   VARCHAR(20)   NULL,       -- Eastern, Central, Mountain, Pacific
    [USURY_CAP_RATE_PCT]             DECIMAL(5,2)  NULL,       -- State maximum interest rate cap
    [DEFICIENCY_ALLOWED_IND]         CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIM_GEO_DEF] CHECK ([DEFICIENCY_ALLOWED_IND] IN ('Y','N')),
    [REDEMPTION_PERIOD_DAYS_NBR]     SMALLINT      NULL,       -- Post-repo redemption window (days)
    [NON_RECOURSE_IND]               CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_GEO_RECOURSE] CHECK ([NON_RECOURSE_IND] IN ('Y','N')),
    [PRE_REPO_NOTICE_REQUIRED_IND]   CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_GEO_PREREPO] CHECK ([PRE_REPO_NOTICE_REQUIRED_IND] IN ('Y','N')),
    [ACTIVE_IND]                     CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIM_GEO_ACTIVE] CHECK ([ACTIVE_IND] IN ('Y','N')),
    [CREATE_TS]                      DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                      DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_GEOGRAPHY] PRIMARY KEY CLUSTERED ([GEOGRAPHY_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_GEOGRAPHY_STATE] ON [dbo].[DIM_GEOGRAPHY] ([STATE_CD]);
GO

-- ============================================================
-- DIM_EMPLOYEE
-- Employee master for collectors, underwriters, and managers (SCD Type 2)
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_EMPLOYEE]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_EMPLOYEE];
GO
CREATE TABLE [dbo].[DIM_EMPLOYEE] (
    [EMPLOYEE_SK]                INT           NOT NULL IDENTITY(1,1),
    [EMPLOYEE_ID]                VARCHAR(20)   NOT NULL,   -- HR/payroll employee ID
    [FIRST_NM]                   NVARCHAR(50)  NOT NULL,
    [LAST_NM]                    NVARCHAR(50)  NOT NULL,
    [DEPARTMENT_CD]              VARCHAR(20)   NULL,       -- Collections, Underwriting, Servicing, Recovery, Legal
    [JOB_TITLE_NM]               NVARCHAR(100) NULL,
    [TEAM_NM]                    NVARCHAR(50)  NULL,
    [SUPERVISOR_EMPLOYEE_SK]     INT           NULL,       -- Self-referencing FK to supervisor
    [SITE_CD]                    VARCHAR(20)   NULL,       -- Office or call center site code
    [HIRE_DT]                    DATE          NULL,
    [TERM_DT]                    DATE          NULL,       -- Termination date; NULL if active
    [ACTIVE_IND]                 CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIM_EMP_ACTIVE] CHECK ([ACTIVE_IND] IN ('Y','N')),
    [EFF_DT]                     DATE          NOT NULL,
    [EXP_DT]                     DATE          NULL,
    [CURR_IND]                   CHAR(1)       NOT NULL CONSTRAINT [CK_DIM_EMP_CURR] CHECK ([CURR_IND] IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_EMPLOYEE] PRIMARY KEY CLUSTERED ([EMPLOYEE_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_EMPLOYEE_ID_EFF] ON [dbo].[DIM_EMPLOYEE] ([EMPLOYEE_ID], [EFF_DT]);
GO

-- ============================================================
-- DIM_LOAN_STATUS
-- Loan account status code reference
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_LOAN_STATUS]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_LOAN_STATUS];
GO
CREATE TABLE [dbo].[DIM_LOAN_STATUS] (
    [LOAN_STATUS_SK]         INT           NOT NULL IDENTITY(1,1),
    [LOAN_STATUS_CD]         VARCHAR(20)   NOT NULL,   -- Status code (source system value)
    [LOAN_STATUS_NM]         NVARCHAR(50)  NOT NULL,   -- Display name
    [LOAN_STATUS_DESC]       NVARCHAR(500) NULL,       -- Full description
    [STATUS_CATEGORY_CD]     VARCHAR(20)   NULL,       -- Open, Closed, Default, Special
    [PERFORMING_IND]         CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIM_LS_PERF]   CHECK ([PERFORMING_IND]   IN ('Y','N')),
    [DELINQUENT_IND]         CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_LS_DELIN]  CHECK ([DELINQUENT_IND]   IN ('Y','N')),
    [CHARGE_OFF_IND]         CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_LS_CO]     CHECK ([CHARGE_OFF_IND]   IN ('Y','N')),
    [REPOSSESSION_IND]       CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_LS_REPO]   CHECK ([REPOSSESSION_IND] IN ('Y','N')),
    [BANKRUPTCY_IND]         CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_LS_BK]     CHECK ([BANKRUPTCY_IND]   IN ('Y','N')),
    [CLOSED_IND]             CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_LS_CLOSED] CHECK ([CLOSED_IND]        IN ('Y','N')),
    [SORT_ORDER_NBR]         SMALLINT      NOT NULL DEFAULT 99,
    [ACTIVE_IND]             CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIM_LS_ACTIVE] CHECK ([ACTIVE_IND]        IN ('Y','N')),
    [CREATE_TS]              DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]              DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_LOAN_STATUS] PRIMARY KEY CLUSTERED ([LOAN_STATUS_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_LOAN_STATUS_CD] ON [dbo].[DIM_LOAN_STATUS] ([LOAN_STATUS_CD]);
GO

-- ============================================================
-- DIM_PAYMENT_METHOD
-- Payment method reference
-- ============================================================
IF OBJECT_ID('[dbo].[DIM_PAYMENT_METHOD]', 'U') IS NOT NULL DROP TABLE [dbo].[DIM_PAYMENT_METHOD];
GO
CREATE TABLE [dbo].[DIM_PAYMENT_METHOD] (
    [PAYMENT_METHOD_SK]          INT           NOT NULL IDENTITY(1,1),
    [PAYMENT_METHOD_CD]          VARCHAR(20)   NOT NULL,   -- Method code
    [PAYMENT_METHOD_NM]          NVARCHAR(50)  NOT NULL,   -- Display name (e.g., "Auto-ACH", "Online Debit Card")
    [PAYMENT_METHOD_CATEGORY_CD] VARCHAR(20)   NULL,       -- ACH, Card, Check, Cash, Wire, Other
    [ELECTRONIC_IND]             CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_PM_ELEC]    CHECK ([ELECTRONIC_IND]    IN ('Y','N')),
    [AUTOPAY_IND]                CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_PM_AUTO]    CHECK ([AUTOPAY_IND]        IN ('Y','N')),
    [REAL_TIME_IND]              CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_PM_RT]      CHECK ([REAL_TIME_IND]      IN ('Y','N')),
    [RETURN_ALLOWED_IND]         CHAR(1)       NOT NULL DEFAULT 'N' CONSTRAINT [CK_DIM_PM_RETURN]  CHECK ([RETURN_ALLOWED_IND] IN ('Y','N')),
    [ACTIVE_IND]                 CHAR(1)       NOT NULL DEFAULT 'Y' CONSTRAINT [CK_DIM_PM_ACTIVE]  CHECK ([ACTIVE_IND]         IN ('Y','N')),
    [CREATE_TS]                  DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    [UPDATE_TS]                  DATETIME2(3)  NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT [PK_DIM_PAYMENT_METHOD] PRIMARY KEY CLUSTERED ([PAYMENT_METHOD_SK])
);
CREATE UNIQUE NONCLUSTERED INDEX [UX_DIM_PAYMENT_METHOD_CD] ON [dbo].[DIM_PAYMENT_METHOD] ([PAYMENT_METHOD_CD]);
GO

PRINT 'Dimension tables created successfully.';
GO
