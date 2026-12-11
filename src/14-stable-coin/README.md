# Stable Coin

- Portal assignment: **Stable Coin**
- PDF reference: PDF #18
- Batch: C - Advanced
- Status: DONE locally — 6 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Patrick Collins style: deposit collateral, value it with a price feed, mint dollar-targeting stablecoin; show price drop changes health factor and when liquidation is possible.

## Contracts to build

- `DecentralizedStableCoin.sol (ERC20)`
- `DSCEngine.sol (collateral, mint/burn, health factor, liquidate)`
- `Mock price feed for local tests`

## Tests required

- [x] Deposit collateral + mint within limit
- [x] Mint beyond health factor reverts
- [x] Price drop lowers health factor below 1
- [x] Liquidation of unhealthy position works
- [x] Healthy position cannot be liquidated

## Evidence to record here (only after really running it)

`forge test --match-path "test/14-stable-coin/*" -vv` — 6 passed (mock feed, ETH $2,000):
- deposit 10 ETH ($20,000), mint 5,000 DSC, health factor exactly 2.0
- minting $10,001 (above 50% threshold) reverts
- price drop to $800: health factor falls to 0.8 (< 1, liquidatable)
- liquidation repaying $1,000 debt seizes 1.375 ETH (1.25 + 10% bonus), debt falls to $4,000
- healthy position cannot be liquidated; burning DSC reduces debt
## Needs / depends on

Biggest single assignment. Mock feed locally; real Chainlink feed only on fork/testnet.

## How to run

```bash
forge test --match-path "test/14-stable-coin/*" -vv
```
