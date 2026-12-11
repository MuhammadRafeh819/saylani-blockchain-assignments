# EIP-712

- Portal assignment: **EIP-712**
- PDF reference: PDF #12
- Batch: B - Intermediate
- Status: DONE locally — 4 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Define a payment message (recipient + amount), sign with a domain identifying chain + verifying contract, verify on-chain.

## Contracts to build

- `EIP712PaymentVerifier.sol (domain separator, typehash, struct hash)`

## Tests required

- [x] Valid typed-data signature verifies
- [x] Wrong amount/recipient fails
- [x] Signature for different chainId/verifyingContract fails (domain binding)

## Evidence to record here (only after really running it)

`forge test --match-path "test/10-eip712/*" -vv` — 4 passed:
- Payment(recipient, 100 ether) typed-data signature verifies
- changing amount or recipient fails verification
- same signature fails on a second verifier contract (domain separator binds
  chain ID + verifying contract, preventing replay elsewhere)

Domain: name "EIP712Payment", version "1". Type: Payment(address recipient,uint256 amount).
## Needs / depends on

Builds on 09.

## How to run

```bash
forge test --match-path "test/10-eip712/*" -vv
```
