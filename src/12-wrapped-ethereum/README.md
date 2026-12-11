# Wrapped Ethereum

- Portal assignment: **Wrapped Ethereum**
- PDF reference: PDF #17
- Batch: B - Intermediate
- Status: DONE locally — 4 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Wrapper mints 1 WETH per ETH deposited; unwrap burns WETH and returns same ETH amount.

## Contracts to build

- `WETH.sol (deposit/withdraw, ERC20)`

## Tests required

- [x] Deposit 1 ETH -> 1 WETH
- [x] Withdraw part -> WETH burned, ETH returned
- [x] Withdraw more than balance reverts
- [x] Total supply == ETH held by contract

## Evidence to record here (only after really running it)

`forge test --match-path "test/12-wrapped-ethereum/*" -vv` — 4 passed:
- deposit 3 ETH mints 3 WETH (1:1)
- withdraw 1 WETH burns it and returns 1 ETH; invariant totalSupply == ETH held
- withdrawing more than balance reverts
- plain ETH transfer to the contract also wraps (receive -> deposit)
## Needs / depends on

Builds on 04.

## How to run

```bash
forge test --match-path "test/12-wrapped-ethereum/*" -vv
```
