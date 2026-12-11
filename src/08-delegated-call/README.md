# Delegated Call

- Portal assignment: **Delegated Call**
- PDF reference: PDF #15
- Batch: B - Intermediate
- Status: DONE locally — 2 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Contract A runs code from contract B via delegatecall() with matching storage layouts; compare both contracts' stored values and record msg.sender seen by delegated code.

## Contracts to build

- `DelegateLogic.sol (B)`
- `DelegateCaller.sol (A, same storage layout)`

## Tests required

- [x] A storage changes, B storage unchanged
- [x] msg.sender inside delegated code is the original caller, not A
- [x] Document storage-layout risk in README

## Evidence to record here (only after really running it)

`forge test --match-path "test/08-delegated-call/*" -vv` — 2 passed:
- A delegatecalls B.setValue(99): A's storedValue becomes 99, B's stays 0
- delegated code saw the original user as msg.sender (not A), recorded in A's lastSender

Storage layouts match slot-for-slot (slot 0 value, slot 1 lastSender); a mismatch
would overwrite the wrong variables in A — the classic proxy bug.
## Needs / depends on

Builds on 07. Layout mismatch = security bug; README must explain.

## How to run

```bash
forge test --match-path "test/08-delegated-call/*" -vv
```
