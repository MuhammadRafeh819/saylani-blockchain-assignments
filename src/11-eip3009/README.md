# EIP-3009

- Portal assignment: **EIP-3009**
- PDF reference: PDF #13
- Batch: B - Intermediate
- Status: DONE locally — 4 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Token holder signs a transfer (recipient, amount, validity window, unique nonce); a second wallet submits it and pays gas; authorization works only once.

## Contracts to build

- `TransferWithAuthorization token (EIP-712 based) or verifier + ERC20`

## Tests required

- [x] Relayer submits holder's signed authorization, tokens move
- [x] Replay with same nonce reverts
- [x] Expired / not-yet-valid authorization reverts
- [x] Wrong signer reverts

## Evidence to record here (only after really running it)

`forge test --match-path "test/11-eip3009/*" -vv` — 4 passed:
- holder signs TransferWithAuthorization (100 AUTH, validity window, unique nonce);
  a separate relayer submits it and pays gas; tokens move holder -> recipient
- replaying the same nonce reverts (authorization works exactly once)
- expired authorization reverts; wrong signer reverts
## Needs / depends on

Builds on 04 + 10.

## How to run

```bash
forge test --match-path "test/11-eip3009/*" -vv
```
