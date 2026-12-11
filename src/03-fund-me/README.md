# Fund Me

- Portal assignment: **Fund Me**
- PDF reference: PDF #3
- Batch: A - Foundation
- Status: DONE locally — 7 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Contract accepts ETH contributions, records amount per address, only owner can withdraw.

## Contracts to build

- `FundMe.sol`
- `Mock price feed or fixed minimum-USD check (decide: Chainlink feed vs simple minimum ETH)`

## Tests required

- [x] Fund updates mapping + balance
- [x] Non-owner withdraw reverts
- [x] Owner withdraw drains balance and resets funders
- [x] Below-minimum fund reverts

## Evidence to record here (only after really running it)

`forge test --match-path "test/03-fund-me/*" -vv` — 7 passed. Mock ETH/USD feed
at $2,000 (8 decimals), minimum contribution $5:
- funding below $5 reverts; 0.1 ETH ($200) is recorded per funder
- funding twice accumulates without duplicating the funder entry
- non-owner withdraw reverts
- owner withdraw drains the contract, pays the owner, resets all funders

Decision: local mock price feed with the real AggregatorV3 interface, so the
same FundMe contract works unchanged with Chainlink's Sepolia ETH/USD feed.
## Needs / depends on

Depends on 01-02. Chainlink feed needs testnet/fork; mock works locally.

## How to run

```bash
forge test --match-path "test/03-fund-me/*" -vv
```
