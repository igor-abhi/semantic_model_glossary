# Insurance Context

Use this context for GAP, CPI, credit life, credit disability, physical damage coverage, policy attachment, force placement, evidence of insurance, insurance claims, total loss, claim proceeds, premium refunds, and insurance-related recoveries.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `DIM_INSURANCE_TYPE` | One row per insurance product type | GAP, CPI, credit life/disability, category, provider, required/financed flags |
| `FACT_INSURANCE_POLICY` | One row per policy associated with a loan | Policy attachment, status, premium, coverage, CPI force placement |
| `FACT_INSURANCE_CLAIM` | One row per claim event against a policy | GAP claims, total loss, claim approval/payment, settlement and benefit amounts |
| `FACT_CPI_MONITORING` | One row per CPI monitoring event | Insurance lapse, notices, force-placement, uninsured days |
| `FACT_PAYMENT` | One row per payment posting | Claim proceeds applied to the loan when linked by `CLAIM_PAYMENT_SK` |
| `FACT_RECOVERY` | One row per post-charge-off recovery | Insurance, GAP, or CPI recoveries after charge-off |

---

## Business Semantics

Insurance policy attachment is based on policies, not claims. Use `FACT_INSURANCE_POLICY` joined to `DIM_INSURANCE_TYPE` for attachment and penetration rates.

Claims are downstream events. GAP claim frequency should use GAP policyholders as the denominator unless the user asks for claim incidence across all funded loans.

CPI force placement indicates borrower insurance was missing or unverified. `FACT_CPI_MONITORING` tracks the monitoring and notice process; `FACT_INSURANCE_POLICY.CPI_FORCED_IND` identifies force-placed CPI policies.

A total loss can involve primary insurance settlement, GAP benefit, deficiency coverage, and payments applied to the loan. Do not treat claim filed amount as claim paid amount.

Insurance proceeds may also appear as post-charge-off recoveries in `FACT_RECOVERY` with recovery types such as Insurance or GAP. Use claim tables for claim operations and recovery tables for post-charge-off liquidation accounting.

---

## Default Date Logic

- Policy effective date: `FACT_INSURANCE_POLICY.EFFECTIVE_DT_SK`
- Policy cancellation: `CANCELLATION_DT_SK`
- CPI force placement: `CPI_FORCE_PLACED_DT_SK` or `FACT_CPI_MONITORING.FORCE_PLACE_DT_SK`
- CPI monitoring: `FACT_CPI_MONITORING.MONITORING_DT_SK`
- Claim filing: `FACT_INSURANCE_CLAIM.CLAIM_FILED_DT_SK`
- Claim payment: `CLAIM_PAID_DT_SK`
- Loss event: `LOSS_EVENT_DT_SK`

---

## Common Metrics

- GAP attachment rate: funded loans with a GAP policy divided by funded loans.
- CPI force-place rate: CPI force-placed policies or monitoring events divided by monitored/active accounts.
- Claim frequency: claims divided by policies for the same insurance type.
- Claim approval rate: approved or paid claims divided by filed claims.
- GAP benefit ratio: approved GAP amount divided by loan balance at loss or submitted GAP amount.
- GAP coverage ratio: deficiency covered amount divided by loan balance at loss minus primary settlement.
- Claim payment lag: days from claim filed to claim paid.
- Premium refund rate: refund amount divided by premium amount on cancelled policies.
- Days uninsured: average `DAYS_UNINSURED_NBR` from CPI monitoring.
- CPI notice-to-force-place days: days from first/second notice to `FORCE_PLACE_DT_SK`.
- Total loss rate: claims with `TOTAL_LOSS_IND = 'Y'` divided by active policies or accounts.

---

## Common Segments

Insurance type, policy status, provider, F&I product flag, premium financed flag, CPI forced flag, claim type, claim status, loss type, dealer, product, credit tier, state, vehicle condition, vintage, and channel.

---

## Ambiguity Handling

- "GAP penetration" means GAP attachment rate on funded loans.
- "CPI" means collateral protection insurance unless the user is discussing a price index, which is outside this data model.
- "Insurance recovery" after charge-off should use `FACT_RECOVERY.RECOVERY_TYPE_CD` rather than only claim tables.
