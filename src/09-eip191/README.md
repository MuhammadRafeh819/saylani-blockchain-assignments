# EIP-191

- Portal assignment: **EIP-191**
- PDF reference: PDF #11
- Batch: B - Intermediate
- Status: DONE locally — 2 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Sign a plain-text message in a wallet; verify in contract by recovering signer; change one word and show signature no longer matches expected signer.

## Contracts to build

- `EIP191Verifier.sol (ECDSA recover with \x19Ethereum Signed Message prefix)`

## Tests required

- [x] Valid signature recovers signer
- [x] Tampered message recovers different address / verification fails

## Evidence to record here (only after really running it)

`forge test --match-path "test/09-eip191/*" -vv` — 2 passed:
- signature over "I approve this payment" recovers the exact signer address
- same signature checked against "I reject this payment" (one word changed)
  recovers a different address and verification fails

EIP-191 prefix ("\x19Ethereum Signed Message:\n" + length) keeps signed
messages separate from signed transactions.
## Needs / depends on

OpenZeppelin ECDSA/MessageHashUtils or manual ecrecover.

## How to run

```bash
forge test --match-path "test/09-eip191/*" -vv
```
