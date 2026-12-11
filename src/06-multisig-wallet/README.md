# MultiSigWallet

- Portal assignment: **MultiSigWallet**
- PDF reference: PDF #10
- Batch: B - Intermediate
- Status: DONE locally — 6 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Wallet with 3 owners requiring 2 distinct approvals to send a payment; one approval is insufficient; executed payment cannot execute again.

## Contracts to build

- `MultiSigWallet.sol`

## Tests required

- [x] Submit transaction
- [x] 1 approval: execute reverts
- [x] 2 approvals: execute succeeds, recipient paid
- [x] Second execute of same tx reverts
- [x] Non-owner cannot submit/approve
- [x] Same owner cannot approve twice

## Evidence to record here (only after really running it)

`forge test --match-path "test/06-multisig-wallet/*" -vv` — 6 passed, 2-of-3 wallet:
- 1 approval: execute reverts (insufficient)
- 2 distinct approvals: 1 ETH payment executes
- executing the same transaction again reverts (paid exactly once)
- same owner approving twice reverts; non-owner submit/approve reverts
- revoking an approval drops it back below threshold
## Needs / depends on

Depends on 02 testing skills.

## How to run

```bash
forge test --match-path "test/06-multisig-wallet/*" -vv
```
