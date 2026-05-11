# Repossession Context

Use this context for repossession orders, repo status, voluntary surrender, redemption, cure/reinstate, repo expenses, auction sale, proceeds, deficiency, and remarketing cycle time.

---

## Core Tables

| Table | Grain | Use For |
|---|---|---|
| `FACT_REPOSSESSION` | One row per repossession order | Repo lifecycle, order date, assignment, redemption, cycle time |
| `DIM_REPOSSESSION_STATUS` | One row per repo status | Status stage and terminal indicators |
| `FACT_REPO_EXPENSE` | One row per repo expense | Assignment, towing, storage, keys, transport, repairs |
| `FACT_VEHICLE_AUCTION` | One row per vehicle sale | Auction sale, gross/net proceeds, sale-to-book ratios |
| `DIM_AUCTION_COMPANY` | One row per auction vendor | Auction company and location |
| `FACT_CHARGE_OFF` | One row per charged-off loan | Deficiency and charge-off after repo |

---

## Business Semantics

Repossession starts with an order, not necessarily a recovered vehicle. Use status and terminal indicators to separate ordered, assigned, recovered, redeemed, cancelled, sold, and closed repossessions.

Voluntary and involuntary repossessions should be reported separately when analyzing borrower behavior or operational cost.

There is one vehicle auction row per repossession when a sale occurs. Use a left join because redeemed/cancelled repos may not have an auction.

Deficiency is the balance remaining after collateral liquidation. Use `FACT_CHARGE_OFF.DEFICIENCY_BALANCE_AMT` when analyzing post-sale loss.

Repo expenses are itemized workflow costs. Use `FACT_REPO_EXPENSE` for invoice/vendor expense analysis and `FACT_VEHICLE_AUCTION` cost columns for costs embedded in sale proceeds.

---

## Default Date Logic

- Repo orders: `FACT_REPOSSESSION.REPO_ORDER_DT_SK`
- Vehicle recovered: `RECOVERED_DT_SK`
- Redemption: `REDEEMED_DT_SK`
- Auction sale: `FACT_VEHICLE_AUCTION.SALE_DT_SK`
- Repo expenses: expense date in `FACT_REPO_EXPENSE`

---

## Common Metrics

- Repossession rate: distinct repossessed loans divided by active or delinquent account population.
- Redemption rate: repossessions with `REDEEMED_DT_SK` divided by repossession orders or recovered units, depending on user wording.
- Average repo cycle time: average `TOTAL_REPO_CYCLE_DAYS_NBR`.
- Average net auction proceeds: average or sum `NET_SALE_PROCEEDS_AMT`.
- Sale-to-NADA ratio: average `SALE_TO_NADA_PCT`.
- Repo expense per unit: total repo expenses divided by repo orders or recovered vehicles.
- Recoupable repo expense rate: recoupable repo expenses divided by total repo expenses.
- Net sale proceeds: `GROSS_SALE_PRICE_AMT - auction/transport/reconditioning/storage/other costs`, or use computed `NET_SALE_PROCEEDS_AMT`.
- Surplus amount: sum `SURPLUS_AMT` where net proceeds exceed balance.
- Deficiency rate: accounts with deficiency divided by sold repossessions.

---

## Common Segments

Repo type, repo status, assignment vendor, auction company, state, credit tier, vintage, MOB, vehicle make/model/condition, voluntary flag, redeemed flag, and charge-off reason.

---

## Ambiguity Handling

- "Repo rate" needs a denominator. Default to active accounts for portfolio incidence; use delinquent accounts when the question is collections effectiveness.
- "Recovered" means vehicle physically recovered, not money recovered.
- "Sold" means collateral auction/disposition, not debt portfolio sale.
