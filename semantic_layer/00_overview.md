# Auto Finance Analytics — Domain Overview

## Purpose

This semantic layer enables Claude and other AI assistants to accurately interpret, reason about, and generate SQL against the Auto Finance Analytics data warehouse. Load this file first before processing any analytical query.

---

## Business Domain

This data warehouse covers the **full auto loan lifecycle** for a consumer auto finance lender — from credit application through loan origination, servicing, payment collection, delinquency management, charge-off, recovery, repossession, bankruptcy, insurance, and credit bureau reporting.

The lender originates auto loans through:
- **Dealer/Indirect channel** — dealerships submit applications via platforms like RouteOne, DealerSocket, or CUDL
- **Direct channel** — borrowers apply directly via online portal or phone
- **Captive channel** — manufacturer-affiliated financing programs

---

## Data Warehouse Architecture

### Naming Conventions

| Prefix | Meaning |
|--------|---------|
| `FACT_` | Fact tables — measurable events or periodic snapshots |
| `DIM_` | Dimension tables — descriptive attributes for filtering and grouping |
| `BRIDGE_` | Bridge tables — many-to-many relationship resolution |

### Key Column Conventions

| Pattern | Meaning |
|---------|---------|
| `_SK` suffix | Surrogate key (INTEGER) — join column; never use for business logic |
| `_ID` or `_NBR` | Natural/business key from source system |
| `_AMT` | Monetary amount in USD (DECIMAL) |
| `_PCT` | Percentage (e.g., 5.25 means 5.25%) |
| `_CNT` or `_NBR` | Count or number |
| `_DT_SK` | Foreign key to DIM_DATE (value = YYYYMMDD integer, e.g., 20240131) |
| `_IND` | Boolean indicator (`'Y'` or `'N'`) — always CHAR(1) |
| `_CD` | Code value — look up in corresponding dimension or reference list |
| `_TM` | Time of day (TIME data type) |
| `_TS` | Timestamp (DATETIME2) |

### Slowly Changing Dimensions (SCD Type 2)

DIM_CUSTOMER, DIM_DEALER, and DIM_EMPLOYEE use SCD Type 2. Each record change creates a new row. To get the current version, always filter `WHERE CURR_IND = 'Y'`. To get the version active at a specific date, join on `EFF_DT <= target_date AND (EXP_DT > target_date OR EXP_DT IS NULL)`.

### Date Joins

All `_DT_SK` columns join to `DIM_DATE.DATE_SK`. The key value is in `YYYYMMDD` format (e.g., `20240131`). Use `DIM_DATE.FULL_DATE` for date arithmetic, `CALENDAR_YEAR_NBR`/`CALENDAR_MONTH_NBR` for period grouping, `FISCAL_YEAR_NBR`/`FISCAL_QTR_NBR` for fiscal reporting.

### Grain Summary

| Table | Grain |
|-------|-------|
| FACT_LOAN_APPLICATION | One row per credit application |
| FACT_CREDIT_DECISION | One row per decision event (multiple per app) |
| FACT_LOAN_ACCOUNT | One row per funded loan — the **central hub** |
| FACT_LOAN_BALANCE | One row per loan per month-end snapshot |
| FACT_PAYMENT | One row per payment posting |
| FACT_DELINQUENCY | One row per loan per month-end snapshot |
| FACT_CHARGE_OFF | One row per charge-off event (one per loan max) |
| FACT_RECOVERY | One row per recovery transaction (multiple per charge-off) |
| FACT_REPOSSESSION | One row per repossession order |
| FACT_VEHICLE_AUCTION | One row per vehicle sale (one per repo) |
| FACT_BANKRUPTCY | One row per BK filing per loan |
| FACT_PORTFOLIO_SNAPSHOT | Monthly aggregate per portfolio segment (pre-aggregated) |
| FACT_VINTAGE_PERFORMANCE | One row per vintage × MOB × segment |
| FACT_LOSS_FORECAST | One row per forecast run × forecast period × segment × scenario |

---

## Domain Map

```
ORIGINATION ──────────────────────────────────────────────────────────────┐
  FACT_LOAN_APPLICATION                                                    │
  FACT_CREDIT_DECISION                                                     │
  FACT_CREDIT_BUREAU_INQUIRY                                               │
  FACT_DEALER_RESERVE                                                      │
                                                                           ▼
SERVICING ──────────────────────── FACT_LOAN_ACCOUNT (central hub) ───────┤
  FACT_LOAN_BALANCE                      │                                 │
  FACT_ACCOUNT_STATUS_HISTORY            │                                 │
  FACT_RATE_CHANGE                       │                                 │
  FACT_TITLE_LIEN                        │                                 │
                                         │                                 │
PAYMENTS ──────────────────────────────  │                                 │
  FACT_PAYMENT                           │                                 │
  FACT_PAYMENT_REVERSAL                  │                                 │
  FACT_FEE_ASSESSMENT                    │                                 │
  FACT_AUTOPAY_ENROLLMENT                │                                 │
  FACT_PAYOFF_QUOTE                      │                                 │
                                         │                                 │
DELINQUENCY & COLLECTIONS ─────────────  │                                 │
  FACT_DELINQUENCY                       │                                 │
  FACT_COLLECTION_ACTIVITY               │                                 │
  FACT_PROMISE_TO_PAY                    │                                 │
  FACT_LOSS_MITIGATION                   │                                 │
  FACT_SKIP_TRACE                        │                                 │
                                         │                                 │
CHARGE-OFF & RECOVERY ─────────────────  │                                 │
  FACT_CHARGE_OFF                        │                                 │
  FACT_RECOVERY                          │                                 │
  FACT_RECOVERY_EXPENSE                  │                                 │
  FACT_PORTFOLIO_SALE                    │                                 │
                                         │                                 │
REPOSSESSION ──────────────────────────  │                                 │
  FACT_REPOSSESSION                      │                                 │
  FACT_REPO_EXPENSE                      │                                 │
  FACT_VEHICLE_AUCTION                   │                                 │
                                         │                                 │
BANKRUPTCY ────────────────────────────  │                                 │
  FACT_BANKRUPTCY                        │                                 │
  FACT_PROOF_OF_CLAIM                    │                                 │
  FACT_REAFFIRMATION                     │                                 │
  FACT_BK_TRUSTEE_PAYMENT                │                                 │
                                         │                                 │
INSURANCE ─────────────────────────────  │                                 │
  FACT_INSURANCE_POLICY                  │                                 │
  FACT_INSURANCE_CLAIM                   │                                 │
  FACT_CPI_MONITORING                    │                                 │
                                         │                                 │
CREDIT BUREAU ─────────────────────────  │                                 │
  FACT_CREDIT_BUREAU_RPT                 │                                 │
  FACT_CREDIT_SCORE_HISTORY              │                                 │
  FACT_DISPUTE_MANAGEMENT                │                                 │
                                         │                                 │
PORTFOLIO PERFORMANCE ─────────────────  │                                 │
  FACT_PORTFOLIO_SNAPSHOT                │                                 │
  FACT_VINTAGE_PERFORMANCE               │                                 │
  FACT_PREPAYMENT                        │                                 │
  FACT_LOSS_FORECAST                     └─────────────────────────────────┘
```

---

## Shared Dimension Tables

All domains share these dimensions via `_SK` foreign keys:

| Dimension | Key Column | Description |
|-----------|-----------|-------------|
| DIM_DATE | DATE_SK | Calendar & fiscal date attributes |
| DIM_CUSTOMER | CUSTOMER_SK | Borrower/co-borrower master (SCD2) |
| DIM_VEHICLE | VEHICLE_SK | Vehicle/collateral attributes |
| DIM_DEALER | DEALER_SK | Dealership/origination partner (SCD2) |
| DIM_PRODUCT | PRODUCT_SK | Loan product type definitions |
| DIM_CREDIT_TIER | CREDIT_TIER_SK | A+/A/B/C/D/E/F risk classifications |
| DIM_GEOGRAPHY | STATE_CD | State-level regulatory & geographic attributes |
| DIM_EMPLOYEE | EMPLOYEE_SK | Collectors, underwriters, managers (SCD2) |
| DIM_LOAN_STATUS | LOAN_STATUS_SK | Loan account status codes |
| DIM_PAYMENT_METHOD | PAYMENT_METHOD_SK | ACH, card, check, etc. |
| DIM_COLLECTION_QUEUE | COLLECTION_QUEUE_SK | Collection queue definitions |
| DIM_REPOSSESSION_STATUS | REPOSSESSION_STATUS_SK | Repo workflow status |
| DIM_AUCTION_COMPANY | AUCTION_COMPANY_SK | Auction/remarketing partners |
| DIM_BANKRUPTCY_CHAPTER | CHAPTER_CD | Chapter 7, 11, 12, 13 definitions |
| DIM_INSURANCE_TYPE | INSURANCE_TYPE_SK | GAP, CPI, Credit Life, etc. |
| DIM_CREDIT_BUREAU | CREDIT_BUREAU_SK | EFX, EXP, TU |

---

## Recommended Query Loading Order

When answering analytics questions:
1. Load `00_overview.md` (this file) — architecture orientation
2. Load `01_business_glossary.md` — term disambiguation
3. Load `02_metrics_catalog.md` — KPI formulas
4. Load `03_domain_relationships.md` — join paths
5. Load the relevant domain context file(s)
6. For insurance questions, load `13_insurance_context.md`; for credit bureau questions, load `14_credit_bureau_context.md`

## LLM Query Interpretation Rules

When a user asks an analytics question, first identify the business domain, grain, time window, population, metric, and requested segmentation. If any of those are missing, infer the safest default from this semantic layer and call out the assumption in the answer.

Default assumptions:
- "Current", "active", or no date specified: use `FACT_LOAN_ACCOUNT` current-state fields and exclude closed accounts via `DIM_LOAN_STATUS.CLOSED_IND = 'N'`.
- Historical balance, delinquency, or portfolio trend: use month-end snapshots (`FACT_LOAN_BALANCE`, `FACT_DELINQUENCY`, or `FACT_PORTFOLIO_SNAPSHOT`) and join date keys to `DIM_DATE`.
- Dashboard or standard segment performance: prefer `FACT_PORTFOLIO_SNAPSHOT`; use account-level facts only when the user asks for custom attributes or loan-level drilldown.
- Vintage analysis: use `FACT_VINTAGE_PERFORMANCE` for standard curves; use `FACT_LOAN_ACCOUNT` plus monthly facts when the requested segmentation is not present in the vintage aggregate.
- Loss analysis: distinguish gross charge-off, recovery, net charge-off, and severity. Do not treat delinquency as loss.

Always protect against double counting when joining one-to-many event tables. Aggregate child facts such as payments, recoveries, collection activities, or expenses to the loan or charge-off grain before joining to account-level populations.

Some relationships are logical in the DDL comments even when not enforced as physical foreign keys in `12_foreign_keys.sql`. Examples include `FACT_RATE_CHANGE`, `FACT_TITLE_LIEN`, `FACT_AUTOPAY_ENROLLMENT`, `FACT_PAYOFF_QUOTE`, `FACT_PROOF_OF_CLAIM`, `FACT_REAFFIRMATION`, `FACT_BK_TRUSTEE_PAYMENT`, `FACT_REPO_EXPENSE`, `FACT_CPI_MONITORING`, `FACT_PREPAYMENT`, and `FACT_LOSS_FORECAST`. Use the data dictionary and column comments to identify these joins, but prefer enforced FK paths where both exist.
