# Auto Finance Analytics — Semantic Layer

A context-based semantic layer enabling Claude to accurately interpret, reason about, and answer analytical questions across the full Auto Finance loan lifecycle.

---

## Repository Structure

```
├── data_model/                  Physical data model (table schemas, DDL)
│   ├── 00_create_database.sql
│   ├── 01_dim_tables.sql        Shared dimension tables
│   ├── 02_fact_origination.sql  Credit application & decisioning
│   ├── 03_fact_loan_servicing.sql  Loan accounts, balances, status history
│   ├── 04_fact_payments.sql     Payment transactions & reversals
│   ├── 05_fact_delinquency_collections.sql
│   ├── 06_fact_charge_off_recovery.sql
│   ├── 07_fact_repossession.sql
│   ├── 08_fact_bankruptcy.sql
│   ├── 09_fact_insurance.sql
│   ├── 10_fact_credit_bureau.sql
│   ├── 11_fact_portfolio_performance.sql
│   └── 12_foreign_keys.sql
│
├── data_dictionary/             Field-level definitions generated from DDL
│   ├── 00_index.md              Master index of all tables, fields, and relationships
│   ├── 01_dimensions_dd.md
│   ├── 02_origination_dd.md
│   ├── 03_loan_servicing_dd.md
│   ├── 04_payments_dd.md
│   ├── 05_delinquency_collections_dd.md
│   ├── 06_charge_off_recovery_dd.md
│   ├── 07_repossession_dd.md
│   ├── 08_bankruptcy_dd.md
│   ├── 09_insurance_dd.md
│   ├── 10_credit_bureau_dd.md
│   └── 11_portfolio_performance_dd.md
│
├── scripts/
│   └── generate_data_dictionary.js  Regenerates dictionary markdown from SQL DDL
│
└── semantic_layer/              Context files for Claude / LLM consumption
    ├── 00_overview.md           Domain primer — Auto Finance business context
    ├── 01_business_glossary.md  Canonical definitions of all business terms
    ├── 02_metrics_catalog.md    KPI definitions with calculation formulas
    ├── 03_domain_relationships.md  How domains and tables connect
    ├── 04_query_patterns.md     Common analytical questions & SQL patterns
    ├── 05_origination_context.md
    ├── 06_servicing_context.md
    ├── 07_collections_context.md
    ├── 08_charge_off_context.md
    ├── 09_repossession_context.md
    ├── 10_bankruptcy_context.md
    ├── 11_portfolio_context.md
    ├── 12_regulatory_context.md
    ├── 13_insurance_context.md
    └── 14_credit_bureau_context.md
```

---

## How to Use This Semantic Layer

### For Claude / AI Assistants
Load the semantic layer files as system context before processing user analytics queries. The recommended loading order:
1. `semantic_layer/00_overview.md` — domain orientation
2. `semantic_layer/01_business_glossary.md` — term disambiguation
3. `semantic_layer/02_metrics_catalog.md` — KPI formulas
4. `semantic_layer/03_domain_relationships.md` — join paths
5. Relevant domain context file(s) based on the user's question
6. Corresponding data model file(s) for schema detail

### For Analysts
Use the data dictionary as a field reference and the semantic layer metric catalog as the authoritative source for KPI calculations.

---

## Domain Coverage

| Domain | Key Business Questions |
|--------|----------------------|
| Origination | Approval rates, credit tier mix, dealer production, channel performance |
| Servicing | Portfolio balance, payment performance, status distribution |
| Payments | Payment frequency, ACH penetration, NSF rates |
| Delinquency | Roll rates, DPD buckets, vintage delinquency curves |
| Collections | Contact rates, PTP kept rates, collector productivity |
| Charge-off | Gross/net loss rates, vintage loss curves, severity |
| Recovery | Recovery rates, collector fees, net recovery |
| Repossession | Repo rates, cycle time, deficiency balances |
| Bankruptcy | BK rate by chapter, cure rates, POC amounts |
| Insurance | Attachment rates, GAP claim frequency, loss ratios |
| Credit Bureau | Score migration, bureau reporting accuracy |
| Portfolio | AUM trends, concentration risk, prepayment speeds |

---

## Data Warehouse Conventions

- **Prefix `FACT_`** — fact tables containing measurable events or snapshots
- **Prefix `DIM_`** — dimension tables containing descriptive attributes
- **Prefix `BRIDGE_`** — bridge tables for many-to-many relationships
- **Surrogate keys** — all tables use an integer surrogate key (`_SK` suffix) as PK
- **Natural/business keys** — stored as `_ID` or `_NBR` fields
- **Effective dating** — slowly changing dimensions use `EFF_DT` / `EXP_DT` / `CURR_IND`
- **Audit columns** — all tables include `CREATE_TS`, `UPDATE_TS`, `SOURCE_SYSTEM_CD`
- **Currency** — monetary amounts are stored as USD `DECIMAL` values unless noted
- **Date grain** — snapshot facts are monthly unless noted; event facts are daily
