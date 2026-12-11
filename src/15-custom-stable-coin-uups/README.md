# Custom Stable Coin UUPS

- Portal assignment: **Custom Stable Coin UUPS**
- PDF reference: PDF #19
- Batch: C - Advanced
- Status: DONE locally — 5 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Collateral stablecoin charging flat $1 per successful mint to treasury. UUPS version: V1 fee-free, open a borrower position, upgrade engine to V2 introducing fee; proxy address, collateral and debt preserved; next mint sends $1 to treasury.

## Contracts to build

- `Stablecoin engine V1 (UUPS, no fee)`
- `Engine V2 (adds $1 mint fee to treasury)`
- `Upgrade script`

## Tests required

- [x] V1: deposit + mint, no fee taken
- [x] Upgrade to V2 via same proxy
- [x] Collateral + debt unchanged after upgrade
- [x] V2 mint sends exactly $1 worth to treasury
- [x] Fee accounting does not break health factor checks

## Evidence to record here (only after really running it)

`forge test --match-path "test/15-custom-stable-coin-uups/*" -vv` — 5 passed:
- V1 (fee-free): deposit 10 ETH, mint 5,000 DSC, treasury receives 0
- upgrade engine to V2 via same proxy: collateral (10 ETH) and debt (5,000 DSC) preserved
- V2 mint of 1,000 DSC: treasury receives exactly 1 DSC ($1 fee), minter receives 999,
  debt increases by the full 1,000
- minting at/below the $1 fee reverts; non-owner upgrade reverts

Fee decision: charged in DSC out of the minted amount (debt = full amount).
## Needs / depends on

Builds on 13 + 14. Decide fee denomination: $1 in stablecoin vs collateral - document choice.

## How to run

```bash
forge test --match-path "test/15-custom-stable-coin-uups/*" -vv
```
