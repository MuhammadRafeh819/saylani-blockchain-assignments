# Testing

- Portal assignment: **Testing**
- PDF reference: PDF #8 (testing part)
- Batch: A - Foundation
- Status: DONE locally — 6 tests passed (incl. 2 fuzz tests, 256 runs each) (2026-12-11). Not yet pushed/submitted.

## Objective

Show Foundry testing properly: unit tests, revert tests, fuzz tests, and setUp fixtures on a small contract.

## Contracts to build

- `Counter.sol or reuse SimpleStorage.sol`

## Tests required

- [x] Happy-path test
- [x] vm.expectRevert test
- [x] Fuzz test (random inputs)
- [x] setUp() fixture used across tests

## Evidence to record here (only after really running it)

`forge test --match-path "test/02-testing/*" -vv` — 6 passed, including:
- setUp() fixture creating a fresh Counter per test
- happy-path increment/decrement with event check
- `vm.expectRevert` for decrement at zero
- fuzz tests: `testFuzzSetCount` and `testFuzzIncrementFromAnyValue` (256 runs each)
## Needs / depends on

Depends on 01.

## How to run

```bash
forge test --match-path "test/02-testing/*" -vv
```
