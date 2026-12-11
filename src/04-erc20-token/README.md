# ERC-20 Token

- Portal assignment: **ERC-20 Token**
- PDF reference: PDF #4
- Batch: A - Foundation
- Status: DONE locally — 5 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Create a fungible token; transfer between two wallets; approve + transferFrom with a limited allowance.

## Contracts to build

- `MyToken.sol (OpenZeppelin ERC20)`

## Tests required

- [x] Initial supply to deployer
- [x] transfer moves balance
- [x] approve sets allowance
- [x] transferFrom spends within allowance and reverts above it

## Evidence to record here (only after really running it)

`forge test --match-path "test/04-erc20-token/*" -vv` — 5 passed:
- 1,000,000 MTK initial supply minted to deployer
- transfer between two wallets (100 MTK, then 40 MTK onward)
- approve 30 MTK allowance, spender transferFrom 25 MTK, allowance left = 5 MTK
- transferFrom above allowance reverts; transfer above balance reverts
## Needs / depends on

OpenZeppelin contracts dependency.

## How to run

```bash
forge test --match-path "test/04-erc20-token/*" -vv
```
