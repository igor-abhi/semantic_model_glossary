# Auto Finance Analytics - Repossession Data Dictionary

Generated from `data_model/07_fact_repossession.sql`. Use this file for field-level definitions, data types, key relationships, nullability, defaults, and computed-column notes.

## Tables

| Table | Grain | Columns | Primary Key | Foreign Keys |
|---|---|---:|---|---:|
| `DIM_REPOSSESSION_STATUS` | Repossession workflow status reference | 9 | `REPOSSESSION_STATUS_SK` | 0 |
| `DIM_AUCTION_COMPANY` | Auction company / remarketing partner reference | 14 | `AUCTION_COMPANY_SK` | 0 |
| `FACT_REPOSSESSION` | One row per repossession order | 35 | `REPOSSESSION_SK` | 4 |
| `FACT_REPO_EXPENSE` | One row per repossession expense | 12 | `REPO_EXPENSE_SK` | 0 |
| `FACT_VEHICLE_AUCTION` | One row per vehicle auction/sale | 29 | `VEHICLE_AUCTION_SK` | 5 |

---

## DIM_REPOSSESSION_STATUS

Repossession workflow status reference

- **Domain:** Repossession
- **Grain:** Repossession workflow status reference
- **Primary Key:** REPOSSESSION_STATUS_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/07_fact_repossession.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `REPOSSESSION_STATUS_SK` | INT | No | PK |  | Identity |  |
| `STATUS_CD` | VARCHAR(20) | No | UQ |  |  |  |
| `STATUS_NM` | NVARCHAR(50) | No |  |  |  |  |
| `STATUS_DESC` | NVARCHAR(500) | Yes |  |  |  |  |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `TERMINAL_IND` | CHAR(1) | No |  |  | Default 'N'; Check [TERMINAL_IND] IN ('Y','N') |  |
| `SORT_ORDER_NBR` | SMALLINT | No |  |  | Default 99 |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## DIM_AUCTION_COMPANY

Auction company / remarketing partner reference

- **Domain:** Repossession
- **Grain:** Auction company / remarketing partner reference
- **Primary Key:** AUCTION_COMPANY_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/07_fact_repossession.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `AUCTION_COMPANY_SK` | INT | No | PK |  | Identity |  |
| `AUCTION_COMPANY_ID` | VARCHAR(20) | No | UQ |  |  |  |
| `AUCTION_COMPANY_NM` | NVARCHAR(100) | No |  |  |  |  |
| `AUCTION_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Physical, Online, Hybrid |
| `ADDRESS_LINE1_TXT` | NVARCHAR(100) | Yes |  |  |  |  |
| `CITY_NM` | NVARCHAR(50) | Yes |  |  |  |  |
| `STATE_CD` | CHAR(2) | Yes |  |  |  |  |
| `ZIP_CD` | CHAR(5) | Yes |  |  |  |  |
| `REGION_CD` | VARCHAR(20) | Yes |  |  |  |  |
| `PREFERRED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [PREFERRED_IND] IN ('Y','N') |  |
| `ACTIVE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [ACTIVE_IND] IN ('Y','N') |  |
| `CONTRACT_RATE_PCT` | DECIMAL(5,2) | Yes |  |  |  |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |

---

## FACT_REPOSSESSION

One row per repossession order

- **Domain:** Repossession
- **Grain:** One row per repossession order
- **Primary Key:** REPOSSESSION_SK
- **Foreign Keys:** 4
- **Source DDL:** `data_model/07_fact_repossession.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `REPOSSESSION_SK` | INT | No | PK |  | Identity |  |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `VEHICLE_SK` | INT | No | FK | DIM_VEHICLE.VEHICLE_SK |  | FK -> DIM_VEHICLE |
| `REPO_ORDER_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: order issued |
| `REPO_ASSIGNED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: assigned to agent |
| `REPO_COMPANY_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `REPO_AGENT_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `REPO_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Voluntary, Involuntary, Mechanic Lien, Police Hold |
| `REPO_STATUS_SK` | INT | Yes | FK | DIM_REPOSSESSION_STATUS.REPOSSESSION_STATUS_SK |  | FK -> DIM_REPOSSESSION_STATUS |
| `VEHICLE_SECURED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `VEHICLE_LOCATION_CITY_NM` | NVARCHAR(50) | Yes |  |  |  |  |
| `VEHICLE_LOCATION_STATE_CD` | CHAR(2) | Yes |  |  |  |  |
| `REDEMPTION_ALLOWED_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [REDEMPTION_ALLOWED_IND] IN ('Y','N') |  |
| `REDEMPTION_DEADLINE_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `REDEEMED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE; NULL if not redeemed |
| `REDEMPTION_AMOUNT_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `NOTICE_OF_INTENT_SENT_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE (state required) |
| `NOTICE_OF_SALE_SENT_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE (state required) |
| `PERSONAL_PROPERTY_INVENTORY_IND` | CHAR(1) | No |  |  | Default 'N'; Check [PERSONAL_PROPERTY_INVENTORY_IND] IN ('Y','N') |  |
| `PERSONAL_PROPERTY_RETURNED_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `VEHICLE_CONDITION_AT_REPO_CD` | VARCHAR(20) | Yes |  |  |  | Excellent, Good, Fair, Poor, Damaged |
| `ODOMETER_AT_REPO_NBR` | INT | Yes |  |  |  |  |
| `KEYS_AVAILABLE_IND` | CHAR(1) | No |  |  | Default 'N'; Check [KEYS_AVAILABLE_IND] IN ('Y','N') |  |
| `TITLE_AVAILABLE_IND` | CHAR(1) | No |  |  | Default 'N'; Check [TITLE_AVAILABLE_IND] IN ('Y','N') |  |
| `DAYS_PAST_DUE_AT_REPO_NBR` | SMALLINT | No |  |  | Default 0 |  |
| `PRINCIPAL_BALANCE_AT_REPO_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `TOTAL_BALANCE_AT_REPO_AMT` | DECIMAL(12,2) | Yes |  |  |  |  |
| `REPO_ORDER_TO_SECURE_DAYS_NBR` | SMALLINT | Yes |  |  |  | Cycle time: order to secured |
| `SECURE_TO_SALE_DAYS_NBR` | SMALLINT | Yes |  |  |  | Cycle time: secured to sold |
| `TOTAL_REPO_CYCLE_DAYS_NBR` | SMALLINT | Yes |  |  |  | Total days: order to final disposition |
| `SKIP_IND` | CHAR(1) | No |  |  | Default 'N'; Check [SKIP_IND] IN ('Y','N') |  |
| `STATE_CD` | CHAR(2) | Yes |  |  |  | State of repossession |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_REPO_EXPENSE

Itemized repossession cost tracking

- **Domain:** Repossession
- **Grain:** One row per repossession expense
- **Primary Key:** REPO_EXPENSE_SK
- **Foreign Keys:** 0
- **Source DDL:** `data_model/07_fact_repossession.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `REPO_EXPENSE_SK` | INT | No | PK |  | Identity |  |
| `REPOSSESSION_SK` | INT | No |  |  |  | FK -> FACT_REPOSSESSION |
| `LOAN_ACCOUNT_SK` | INT | No |  |  |  | FK -> FACT_LOAN_ACCOUNT |
| `EXPENSE_DT_SK` | INT | No |  |  |  | FK -> DIM_DATE |
| `EXPENSE_TYPE_CD` | VARCHAR(30) | No |  |  |  | Repo Fee, Storage, Transport, Recon, Keys, Locksmith, Title, Auction Fee |
| `EXPENSE_AMOUNT_AMT` | DECIMAL(8,2) | No |  |  |  |  |
| `VENDOR_NM` | NVARCHAR(100) | Yes |  |  |  |  |
| `INVOICE_NBR` | VARCHAR(30) | Yes |  |  |  |  |
| `RECOUPABLE_IND` | CHAR(1) | No |  |  | Default 'Y'; Check [RECOUPABLE_IND] IN ('Y','N') |  |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |

---

## FACT_VEHICLE_AUCTION

Vehicle auction and final sale disposition

- **Domain:** Repossession
- **Grain:** One row per vehicle auction/sale
- **Primary Key:** VEHICLE_AUCTION_SK
- **Foreign Keys:** 5
- **Source DDL:** `data_model/07_fact_repossession.sql`

| Column | Data Type | Nullable | Key | References | Attributes | Description |
|---|---:|:---:|:---:|---|---|---|
| `VEHICLE_AUCTION_SK` | INT | No | PK |  | Identity |  |
| `REPOSSESSION_SK` | INT | No | FK, UQ | FACT_REPOSSESSION.REPOSSESSION_SK |  | FK -> FACT_REPOSSESSION |
| `LOAN_ACCOUNT_SK` | INT | No | FK | FACT_LOAN_ACCOUNT.LOAN_ACCOUNT_SK |  | FK -> FACT_LOAN_ACCOUNT |
| `VEHICLE_SK` | INT | No | FK | DIM_VEHICLE.VEHICLE_SK |  | FK -> DIM_VEHICLE |
| `AUCTION_COMPANY_SK` | INT | Yes | FK | DIM_AUCTION_COMPANY.AUCTION_COMPANY_SK |  | FK -> DIM_AUCTION_COMPANY |
| `TRANSPORT_TO_AUCTION_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE |
| `AUCTION_DT_SK` | INT | Yes |  |  |  | FK -> DIM_DATE: date of auction event |
| `SALE_DT_SK` | INT | No | FK | DIM_DATE.DATE_SK |  | FK -> DIM_DATE: date sold / finalized |
| `SALE_TYPE_CD` | VARCHAR(20) | Yes |  |  |  | Auction, Private Sale, Dealer Direct, Wholesale, Redeemed |
| `VEHICLE_CONDITION_AT_SALE_CD` | VARCHAR(20) | Yes |  |  |  | Excellent, Good, Fair, Poor |
| `ODOMETER_AT_SALE_NBR` | INT | Yes |  |  |  |  |
| `GROSS_SALE_PRICE_AMT` | DECIMAL(10,2) | No |  |  |  | Gross auction / sale proceeds USD |
| `AUCTION_FEES_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `TRANSPORTATION_COST_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `RECONDITIONING_COST_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `STORAGE_COST_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `OTHER_EXPENSE_AMT` | DECIMAL(8,2) | No |  |  | Default 0 |  |
| `NET_SALE_PROCEEDS_AMT` | Computed | Computed |  |  | AS ([GROSS_SALE_PRICE_AMT] - [AUCTION_FEES_AMT] - [TRANSPORTATION_COST_AMT] - [RECONDITIONING_COST_AMT] - [STORAGE_COST_AMT] - [OTHER_EXPENSE_AMT]) PERSISTED |  |
| `BOOK_VALUE_AT_SALE_AMT` | DECIMAL(10,2) | Yes |  |  |  | NADA/KBB value at time of sale USD |
| `LOAN_BALANCE_AT_SALE_AMT` | DECIMAL(12,2) | Yes |  |  |  | Loan balance at time of sale USD |
| `DEFICIENCY_BALANCE_AMT` | DECIMAL(12,2) | Yes |  |  |  | Loan balance - net proceeds (may be negative = surplus) |
| `SURPLUS_AMT` | DECIMAL(10,2) | No |  |  | Default 0 | Amount owed to borrower if > 0 |
| `REDEMPTION_OCCURRED_IND` | CHAR(1) | No |  |  | Default 'N'; Check [REDEMPTION_OCCURRED_IND] IN ('Y','N') |  |
| `SOLD_TO_NM` | NVARCHAR(100) | Yes |  |  |  | Buyer name for private sales |
| `NADA_VALUE_AT_SALE_AMT` | DECIMAL(10,2) | Yes |  |  |  |  |
| `SALE_TO_NADA_PCT` | DECIMAL(5,2) | Yes |  |  |  | Gross sale / NADA value (%) |
| `CREATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `UPDATE_TS` | DATETIME2(3) | No |  |  | Default SYSDATETIME() |  |
| `SOURCE_SYSTEM_CD` | VARCHAR(20) | No |  |  |  |  |
