# Auto Finance Analytics - Shared Dimensions Data Dictionary

Generated from `data_model/01_dim_tables.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `DIM_DATE` | Calendar and fiscal date dimension | 22 | `DATE_SK` | 0 |
| `DIM_CUSTOMER` | Borrower and co-borrower master (SCD Type 2) | 38 | `CUSTOMER_SK` | 0 |
| `DIM_VEHICLE` | Vehicle / collateral master | 29 | `VEHICLE_SK` | 0 |
| `DIM_DEALER` | Dealership / origination partner master (SCD Type 2) | 29 | `DEALER_SK` | 0 |
| `DIM_PRODUCT` | Loan product type definitions | 20 | `PRODUCT_SK` | 0 |
| `DIM_CREDIT_TIER` | Internal credit risk tier classification | 15 | `CREDIT_TIER_SK` | 0 |
| `DIM_GEOGRAPHY` | State-level geographic reference with regulatory attributes | 16 | `GEOGRAPHY_SK` | 0 |
| `DIM_EMPLOYEE` | Employee master for collectors, underwriters, and managers (SCD Type 2) | 17 | `EMPLOYEE_SK` | 0 |
| `DIM_LOAN_STATUS` | Loan account status code reference | 15 | `LOAN_STATUS_SK` | 0 |
| `DIM_PAYMENT_METHOD` | Payment method reference | 11 | `PAYMENT_METHOD_SK` | 0 |

---

## DIM_DATE

Calendar and fiscal date dimension

- **Domain:** Shared Dimensions
- **Grain:** Calendar and fiscal date dimension
- **Primary Key:** DATE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `DATE_SK` | INT | No | PK |  |  | Surrogate key in YYYYMMDD format (e.g. 20240131) |
| `FULL_DATE` | DATE | No |  |  |  | Calendar date |
| `DAY_OF_WEEK_NBR` | SMALLINT | No |  |  |  | 1=Sunday, 7=Saturday |
| `DAY_OF_WEEK_NM` | VARCHAR(9) | No |  |  |  | 'Monday', 'Tuesday', etc. |
| `DAY_OF_MONTH_NBR` | SMALLINT | No |  |  |  | 1-31 |
| `DAY_OF_YEAR_NBR` | SMALLINT | No |  |  |  | 1-366 |
| `WEEK_OF_YEAR_NBR` | SMALLINT | No |  |  |  | ISO week number |
| `CALENDAR_MONTH_NBR` | SMALLINT | No |  |  |  | 1-12 |
| `CALENDAR_MONTH_NM` | VARCHAR(9) | No |  |  |  | 'January', 'February', etc. |
| `CALENDAR_MONTH_SHORT_NM` | VARCHAR(3) | No |  |  |  | 'Jan', 'Feb', etc. |
| `CALENDAR_QTR_NBR` | SMALLINT | No |  |  |  | 1-4 |
| `CALENDAR_QTR_NM` | VARCHAR(7) | No |  |  |  | 'Q1 2024', etc. |
| `CALENDAR_YEAR_NBR` | SMALLINT | No |  |  |  | 2000-2099 |
| `MONTH_END_IND` | CHAR(1) | No |  |  | Check [MONTH_END_IND] IN ('Y','N') |  |
| `QTR_END_IND` | CHAR(1) | No |  |  | Check [QTR_END_IND] IN ('Y','N') |  |
| `YEAR_END_IND` | CHAR(1) | No |  |  | Check [YEAR_END_IND] IN ('Y','N') |  |
| `BUSINESS_DAY_IND` | CHAR(1) | No |  |  | Check [BUSINESS_DAY_IND] IN ('Y','N') |  |
| `HOLIDAY_NM` | VARCHAR(50) | Yes |  |  |  | Federal holiday name, NULL if not a holiday |
| `FISCAL_MONTH_NBR` | SMALLINT | No |  |  |  | Company fiscal month (1-12) |
| `FISCAL_QTR_NBR` | SMALLINT | No |  |  |  | Company fiscal quarter (1-4) |
| `FISCAL_YEAR_NBR` | SMALLINT | No |  |  |  | Company fiscal year |
| `RELATIVE_MONTH_NBR` | INT | No |  |  |  | 0=current month, -1=prior month |

---

## DIM_CUSTOMER

Borrower and co-borrower master (SCD Type 2)

- **Domain:** Shared Dimensions
- **Grain:** Borrower and co-borrower master (SCD Type 2)
- **Primary Key:** CUSTOMER_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `CUSTOMER_SK` | INT | No | PK |  | Identity |  |
| `CUSTOMER_ID` | VARCHAR(20) | No | UQ |  |  | Natural key from source system |
| `SSN_LAST4` | CHAR(4) | Yes |  |  |  | Last 4 digits only (masked) |
| `SSN_HASH` | VARCHAR(64) | Yes |  |  |  | SHA-256 of full SSN for dedup |
| `FIRST_NM` | NVARCHAR(50) | No |  |  |  |  |
| `MIDDLE_NM` | NVARCHAR(50) | Yes |  |  |  |  |
| `LAST_NM` | NVARCHAR(50) | No |  |  |  |  |
| `SUFFIX_CD` | VARCHAR(5) | Yes |  |  |  | Jr, Sr, III, etc. |
| `BIRTH_DT` | DATE | Yes |  |  |  |  |
| `AGE_AT_APPLICATION_NBR` | SMALLINT | Yes |  |  |  | Age (years) at first auto application |
| `GENDER_CD` | CHAR(1) | Yes |  |  | Check [GENDER_CD] IN ('M','F','U','X') |  |
| `MARITAL_STATUS_CD` | VARCHAR(10) | Yes |  |  |  | Single, Married, Divorced, Separated, Widowed |
| `EMAIL_ADDR` | NVARCHAR(100) | Yes |  |  |  |  |
| `PHONE_HOME_NBR` | VARCHAR(15) | Yes |  |  |  |  |
| `PHONE_CELL_NBR` | VARCHAR(15) | Yes |  |  |  |  |
| `PHONE_WORK_NBR` | VARCHAR(15) | Yes |  |  |  |  |
| `ADDRESS_LINE1_TXT` | NVARCHAR(100) | Yes |  |  |  |  |
| `ADDRESS_LINE2_TXT` | NVARCHAR(50) | Yes |  |  |  |  |
| `CITY_NM` | NVARCHAR(50) | Yes |  |  |  |  |
| `STATE_CD` | CHAR(2) | Yes |  |  |  |  |
| `ZIP_CD` | CHAR(5) | Yes |  |  |  |  |
| `ZIP4_CD` | CHAR(4) | Yes |  |  |  |  |
| `COUNTY_NM` | NVARCHAR(50) | Yes |  |  |  |  |
| `HOUSING_STATUS_CD` | VARCHAR(15) | Yes |  |  |  | Own, Rent, Other, Living with Family |
| `HOUSING_PAYMENT_AMT` | DECIMAL(10,2) | Yes |  |  |  | Monthly housing payment in USD |
| `HOUSING_MONTHS_NBR` | INT | Yes |  |  |  | Months at current address |
| `EMPLOYER_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `EMPLOYMENT_STATUS_CD` | VARCHAR(20) | Yes |  |  |  | Full-Time, Part-Time, Self-Employed, Retired, Unemployed |
| `INCOME_STATED_AMT` | DECIMAL(10,2) | Yes |  |  |  | Stated monthly gross income USD |
| `INCOME_VERIFIED_AMT` | DECIMAL(10,2) | Yes |  |  |  | Verified monthly gross income USD |
| `INCOME_VERIFICATION_CD` | VARCHAR(20) | Yes |  |  |  | Paystub, Tax Return, Bank Statement, Stated |
| `EMPLOYMENT_MONTHS_NBR` | INT | Yes |  |  |  | Months at current employer |
| `EFF_DT` | DATE | No | UQ |  |  | SCD Type 2 effective date |
| `EXP_DT` | DATE | Yes |  |  |  | SCD Type 2 expiration date; NULL = current |
| `CURR_IND` | CHAR(1) | No |  |  | Check [CURR_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## DIM_VEHICLE

Vehicle / collateral master

- **Domain:** Shared Dimensions
- **Grain:** Vehicle / collateral master
- **Primary Key:** VEHICLE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `VEHICLE_SK` | INT | No | PK |  | Identity |  |
| `VIN` | CHAR(17) | No | UQ |  |  | NHTSA 17-character VIN |
| `VEHICLE_YEAR_NBR` | SMALLINT | No |  |  |  | Model year |
| `MAKE_NM` | VARCHAR(50) | No |  |  |  | Ford, Toyota, Honda, etc. |
| `MODEL_NM` | VARCHAR(50) | No |  |  |  | F-150, Camry, Civic, etc. |
| `TRIM_NM` | VARCHAR(50) | Yes |  |  |  | XLT, LE, EX, etc. |
| `BODY_STYLE_CD` | VARCHAR(20) | Yes |  |  |  | Sedan, SUV, Truck, Coupe, Convertible, Van, Wagon |
| `FUEL_TYPE_CD` | VARCHAR(15) | Yes |  |  |  | Gasoline, Diesel, Hybrid, Electric, Plug-in Hybrid |
| `TRANSMISSION_CD` | VARCHAR(10) | Yes |  |  |  | Automatic, Manual, CVT |
| `ENGINE_DESC` | VARCHAR(50) | Yes |  |  |  | 3.5L V6 EcoBoost, 2.0L I4, etc. |
| `DRIVETRAIN_CD` | VARCHAR(5) | Yes |  |  |  | FWD, RWD, AWD, 4WD |
| `COLOR_EXTERIOR_NM` | VARCHAR(30) | Yes |  |  |  |  |
| `COLOR_INTERIOR_NM` | VARCHAR(30) | Yes |  |  |  |  |
| `ODOMETER_AT_ORIGINATION_NBR` | INT | Yes |  |  |  | Miles at loan origination |
| `VEHICLE_CONDITION_CD` | VARCHAR(5) | Yes |  |  | Check [VEHICLE_CONDITION_CD] IN ('New','Used','CPO') |  |
| `VEHICLE_AGE_AT_ORIGINATION_NBR` | SMALLINT | Yes |  |  |  | Vehicle age in years at origination |
| `MSRP_AMT` | DECIMAL(10,2) | Yes |  |  |  | Manufacturer Suggested Retail Price USD |
| `INVOICE_AMT` | DECIMAL(10,2) | Yes |  |  |  | Dealer invoice price USD |
| `NADA_RETAIL_AMT` | DECIMAL(10,2) | Yes |  |  |  | NADA retail book value at origination USD |
| `NADA_TRADE_AMT` | DECIMAL(10,2) | Yes |  |  |  | NADA trade-in value USD |
| `KBB_RETAIL_AMT` | DECIMAL(10,2) | Yes |  |  |  | Kelley Blue Book retail USD |
| `KBB_TRADE_AMT` | DECIMAL(10,2) | Yes |  |  |  | Kelley Blue Book trade-in USD |
| `BLACKBOOK_AMT` | DECIMAL(10,2) | Yes |  |  |  | Black Book wholesale value USD |
| `VEHICLE_TYPE_CD` | VARCHAR(15) | Yes |  |  |  | Passenger Car, Light Truck, Motorcycle, RV, Marine |
| `LUXURY_IND` | CHAR(1) | No |  |  | Default 'N'; Check [LUXURY_IND] IN ('Y','N') |  |
| `ELECTRIC_RANGE_MILES_NBR` | SMALLINT | Yes |  |  |  | EV/PHEV only |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## DIM_DEALER

Dealership / origination partner master (SCD Type 2)

- **Domain:** Shared Dimensions
- **Grain:** Dealership / origination partner master (SCD Type 2)
- **Primary Key:** DEALER_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `DEALER_SK` | INT | No | PK |  | Identity |  |
| `DEALER_ID` | VARCHAR(20) | No | UQ |  |  | Source system dealer identifier |
| `DEALER_NM` | NVARCHAR(100) | No |  |  |  | Legal dealership name |
| `DBA_NM` | NVARCHAR(100) | Yes |  |  |  | Doing Business As name |
| `DEALER_NUMBER` | VARCHAR(15) | Yes |  |  |  | Lender-assigned dealer number |
| `DEALER_GROUP_NM` | NVARCHAR(100) | Yes |  |  |  | Parent dealer group (e.g., AutoNation, Sonic) |
| `CHANNEL_CD` | VARCHAR(20) | Yes |  |  |  | Franchise, Independent, Captive, Online, Direct |
| `DEALER_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | New, Used, New & Used |
| `ADDRESS_LINE1_TXT` | NVARCHAR(100) | Yes |  |  |  |  |
| `CITY_NM` | NVARCHAR(50) | Yes |  |  |  |  |
| `STATE_CD` | CHAR(2) | Yes |  |  |  |  |
| `ZIP_CD` | CHAR(5) | Yes |  |  |  |  |
| `REGION_CD` | VARCHAR(20) | Yes |  |  |  | Lender sales region |
| `DISTRICT_CD` | VARCHAR(20) | Yes |  |  |  | Lender sales district |
| `TERRITORY_CD` | VARCHAR(20) | Yes |  |  |  | Lender sales territory |
| `DEALER_STATUS_CD` | VARCHAR(15) | Yes |  |  |  | Active, Inactive, Suspended, Terminated |
| `DEALER_TIER_CD` | VARCHAR(10) | Yes |  |  |  | Preferred, Standard, Probation |
| `RELATIONSHIP_START_DT` | DATE | Yes |  |  |  | Date dealer relationship began |
| `RELATIONSHIP_END_DT` | DATE | Yes |  |  |  | Date relationship ended; NULL if active |
| `OEM_CD` | VARCHAR(20) | Yes |  |  |  | Primary OEM affiliation (Ford, GM, Toyota...) |
| `FLOORPLAN_LENDER_NM` | NVARCHAR(50) | Yes |  |  |  | Floor plan/inventory lender |
| `DEALER_PRINCIPAL_NM` | NVARCHAR(100) | Yes |  |  |  | Primary contact or dealer principal |
| `PHONE_NBR` | VARCHAR(15) | Yes |  |  |  |  |
| `EFF_DT` | DATE | No | UQ |  |  |  |
| `EXP_DT` | DATE | Yes |  |  |  |  |
| `CURR_IND` | CHAR(1) | No |  |  | Check [CURR_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## DIM_PRODUCT

Loan product type definitions

- **Domain:** Shared Dimensions
- **Grain:** Loan product type definitions
- **Primary Key:** PRODUCT_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PRODUCT_SK` | INT | No | PK |  | Identity |  |
| `PRODUCT_CD` | VARCHAR(20) | No | UQ |  |  | Product code (unique) |
| `PRODUCT_NM` | NVARCHAR(100) | No |  |  |  | Full product name |
| `PRODUCT_CATEGORY_CD` | VARCHAR(30) | Yes |  |  |  | Retail, Lease, Balloon, Fleet, Commercial |
| `VEHICLE_CONDITION_CD` | VARCHAR(5) | Yes |  |  |  | New, Used, CPO |
| `RATE_TYPE_CD` | VARCHAR(10) | Yes |  |  |  | Fixed, Variable, Step |
| `COLLATERAL_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Auto, Truck, Motorcycle, RV, Marine, ATV |
| `MAX_LTV_PCT` | DECIMAL(5,2) | Yes |  |  |  | Maximum LTV allowed (%) |
| `MAX_TERM_MONTHS_NBR` | SMALLINT | Yes |  |  |  | Maximum loan term in months |
| `MIN_TERM_MONTHS_NBR` | SMALLINT | Yes |  |  |  | Minimum loan term in months |
| `MIN_LOAN_AMT` | DECIMAL(10,2) | Yes |  |  |  | Minimum loan amount USD |
| `MAX_LOAN_AMT` | DECIMAL(10,2) | Yes |  |  |  | Maximum loan amount USD |
| `MAX_VEHICLE_AGE_YEARS_NBR` | SMALLINT | Yes |  |  |  | Max vehicle age at origination |
| `MAX_MILEAGE_NBR` | INT | Yes |  |  |  | Maximum odometer miles allowed |
| `PREPAYMENT_PENALTY_IND` | CHAR(1) | No |  |  | Default 'N'; Check [PREPAYMENT_PENALTY_IND] IN ('Y','N') |  |
| `SUBPRIME_IND` | CHAR(1) | No |  |  | Default 'N'; Check [SUBPRIME_IND] IN ('Y','N') |  |
| `PROGRAM_CD` | VARCHAR(30) | Yes |  |  |  | Special program (OEM subvented, employee, etc.) |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## DIM_CREDIT_TIER

Internal credit risk tier classification

- **Domain:** Shared Dimensions
- **Grain:** Internal credit risk tier classification
- **Primary Key:** CREDIT_TIER_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `CREDIT_TIER_SK` | INT | No | PK |  | Identity |  |
| `CREDIT_TIER_CD` | VARCHAR(10) | No | UQ |  |  | A+, A, B, C, D, E, F |
| `CREDIT_TIER_NM` | NVARCHAR(50) | No |  |  |  | Display name |
| `CREDIT_TIER_DESC` | NVARCHAR(500) | Yes |  |  |  | Full description |
| `FICO_SCORE_MIN_NBR` | SMALLINT | Yes |  |  |  | Minimum FICO score for this tier |
| `FICO_SCORE_MAX_NBR` | SMALLINT | Yes |  |  |  | Maximum FICO score for this tier |
| `RISK_CATEGORY_CD` | VARCHAR(20) | Yes |  |  |  | Super Prime, Prime, Near-Prime, Subprime, Deep Subprime |
| `EXPECTED_LOSS_RATE_PCT` | DECIMAL(5,3) | Yes |  |  |  | Historical expected net loss rate (%) |
| `MAX_LTV_PCT` | DECIMAL(5,2) | Yes |  |  |  | Max LTV allowed for this tier |
| `MAX_PTI_PCT` | DECIMAL(5,2) | Yes |  |  |  | Max payment-to-income allowed |
| `MAX_DTI_PCT` | DECIMAL(5,2) | Yes |  |  |  | Max debt-to-income allowed |
| `SORT_ORDER_NBR` | SMALLINT | No |  |  | Default 99 |  |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## DIM_GEOGRAPHY

State-level geographic reference with regulatory attributes

- **Domain:** Shared Dimensions
- **Grain:** State-level geographic reference with regulatory attributes
- **Primary Key:** GEOGRAPHY_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `GEOGRAPHY_SK` | INT | No | PK |  | Identity |  |
| `STATE_CD` | CHAR(2) | No | UQ |  |  | USPS two-letter state code |
| `STATE_NM` | VARCHAR(30) | No |  |  |  | Full state name |
| `REGION_CD` | VARCHAR(20) | Yes |  |  |  | Northeast, Southeast, Midwest, Southwest, West |
| `REGION_NM` | VARCHAR(30) | Yes |  |  |  |  |
| `DIVISION_CD` | VARCHAR(20) | Yes |  |  |  | Census division |
| `DIVISION_NM` | VARCHAR(50) | Yes |  |  |  |  |
| `TIME_ZONE_CD` | VARCHAR(20) | Yes |  |  |  | Eastern, Central, Mountain, Pacific |
| `USURY_CAP_RATE_PCT` | DECIMAL(5,2) | Yes |  |  |  | State maximum interest rate cap |
| `DEFICIENCY_ALLOWED_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [DEFICIENCY_ALLOWED_IND] IN ('Y','N') |  |
| `REDEMPTION_PERIOD_DAYS_NBR` | SMALLINT | Yes |  |  |  | Post-repo redemption window (days) |
| `NON_RECOURSE_IND` | CHAR(1) | No |  |  | Default 'N'; Check [NON_RECOURSE_IND] IN ('Y','N') |  |
| `PRE_REPO_NOTICE_REQUIRED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [PRE_REPO_NOTICE_REQUIRED_IND] IN ('Y','N') |  |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## DIM_EMPLOYEE

Employee master for collectors, underwriters, and managers (SCD Type 2)

- **Domain:** Shared Dimensions
- **Grain:** Employee master for collectors, underwriters, and managers (SCD Type 2)
- **Primary Key:** EMPLOYEE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `EMPLOYEE_SK` | INT | No | PK |  | Identity |  |
| `EMPLOYEE_ID` | VARCHAR(20) | No | UQ |  |  | HR/payroll employee ID |
| `FIRST_NM` | NVARCHAR(50) | No |  |  |  |  |
| `LAST_NM` | NVARCHAR(50) | No |  |  |  |  |
| `DEPARTMENT_CD` | VARCHAR(20) | Yes |  |  |  | Collections, Underwriting, Servicing, Recovery, Legal |
| `JOB_TITLE_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `TEAM_NM` | NVARCHAR(50) | Yes |  |  |  |  |
| `SUPERVISOR_EMPLOYEE_SK` | INT | Yes |  |  |  | Self-referencing FK to supervisor |
| `SITE_CD` | VARCHAR(20) | Yes |  |  |  | Office or call center site code |
| `HIRE_DT` | DATE | Yes |  |  |  |  |
| `TERM_DT` | DATE | Yes |  |  |  | Termination date; NULL if active |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `EFF_DT` | DATE | No | UQ |  |  |  |
| `EXP_DT` | DATE | Yes |  |  |  |  |
| `CURR_IND` | CHAR(1) | No |  |  | Check [CURR_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## DIM_LOAN_STATUS

Loan account status code reference

- **Domain:** Shared Dimensions
- **Grain:** Loan account status code reference
- **Primary Key:** LOAN_STATUS_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `LOAN_STATUS_SK` | INT | No | PK |  | Identity |  |
| `LOAN_STATUS_CD` | VARCHAR(20) | No | UQ |  |  | Status code (source system value) |
| `LOAN_STATUS_NM` | NVARCHAR(50) | No |  |  |  | Display name |
| `LOAN_STATUS_DESC` | NVARCHAR(500) | Yes |  |  |  | Full description |
| `STATUS_CATEGORY_CD` | VARCHAR(20) | Yes |  |  |  | Open, Closed, Default, Special |
| `PERFORMING_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [PERFORMING_IND] IN ('Y','N') |  |
| `DELINQUENT_IND` | CHAR(1) | No |  |  | Default 'N'; Check [DELINQUENT_IND] IN ('Y','N') |  |
| `CHARGE_OFF_IND` | CHAR(1) | No |  |  | Default 'N'; Check [CHARGE_OFF_IND] IN ('Y','N') |  |
| `REPOSSESSION_IND` | CHAR(1) | No |  |  | Default 'N'; Check [REPOSSESSION_IND] IN ('Y','N') |  |
| `BANKRUPTCY_IND` | CHAR(1) | No |  |  | Default 'N'; Check [BANKRUPTCY_IND] IN ('Y','N') |  |
| `CLOSED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [CLOSED_IND] IN ('Y','N') |  |
| `SORT_ORDER_NBR` | SMALLINT | No |  |  | Default 99 |  |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## DIM_PAYMENT_METHOD

Payment method reference

- **Domain:** Shared Dimensions
- **Grain:** Payment method reference
- **Primary Key:** PAYMENT_METHOD_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/01_dim_tables.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `PAYMENT_METHOD_SK` | INT | No | PK |  | Identity |  |
| `PAYMENT_METHOD_CD` | VARCHAR(20) | No | UQ |  |  | Method code |
| `PAYMENT_METHOD_NM` | NVARCHAR(50) | No |  |  |  | Display name (e.g., "Auto-ACH", "Online Debit Card") |
| `PAYMENT_METHOD_CATEGORY_CD` | VARCHAR(20) | Yes |  |  |  | ACH, Card, Check, Cash, Wire, Other |
| `ELECTRONIC_IND` | CHAR(1) | No |  |  | Default 'N'; Check [ELECTRONIC_IND] IN ('Y','N') |  |
| `AUTOPAY_IND` | CHAR(1) | No |  |  | Default 'N'; Check [AUTOPAY_IND] IN ('Y','N') |  |
| `REAL_TIME_IND` | CHAR(1) | No |  |  | Default 'N'; Check [REAL_TIME_IND] IN ('Y','N') |  |
| `RETURN_ALLOWED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [RETURN_ALLOWED_IND] IN ('Y','N') |  |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
