# Low level call

- Portal assignment: **Low level call**
- PDF reference: PDF #14
- Batch: B - Intermediate
- Status: DONE locally — 2 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Contract A calls a function on contract B via call(); check success flag, decode returned data, inspect B storage.

## Contracts to build

- `CallTarget.sol (B)`
- `LowLevelCaller.sol (A)`

## Tests required

- [x] call() succeeds and B storage updated
- [x] Returned data decoded correctly
- [x] Call to reverting function returns success=false (does not bubble unless handled)

## Evidence to record here (only after really running it)

`forge test --match-path "test/07-low-level-call/*" -vv` — 2 passed:
- A calls B.setValue(21) via call(): success=true, returned data decoded as 42,
  B's storage shows 21 and B saw A as msg.sender
- calling B's always-reverting function returns success=false; A does not revert

Key point: call() does not bubble reverts — the success flag must always be checked.
## Needs / depends on

None beyond Foundry.

## How to run

```bash
forge test --match-path "test/07-low-level-call/*" -vv
```
