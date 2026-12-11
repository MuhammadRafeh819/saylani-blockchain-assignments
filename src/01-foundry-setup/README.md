# Foundry Setup

- Portal assignment: **Foundry Setup**
- PDF reference: PDF #8 (part)
- Batch: A - Foundation
- Status: DONE locally — 3 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Set up a Foundry project: build with Forge, run a local Anvil chain, read state with Cast, and run a deployment script.

## Contracts to build

- `SimpleStorage.sol (store/retrieve a value, emit an event on change)`

## Tests required

- [x] Successful store + retrieve
- [x] Event emitted on update
- [x] A call that should revert (e.g. unauthorized or invalid input)

## Evidence to record here (only after really running it)

Local Anvil run (chain 31337), actually executed 2026-12-11:
- `forge build` — success.
- `forge test --match-path "test/01-foundry-setup/*"` — 3 passed.
- Deployed with the script to Anvil: SimpleStorage at `0x5FbDB2315678afecb367f032d93F642f64180aa3` (local chain only, not a public network).
- `cast call <addr> "retrieve()(uint256)"` returned `7`.
- `cast send <addr> "store(uint256)" 42` succeeded; `retrieve()` then returned `42`.

Reading state (`retrieve`) is a free view call. Changing state (`store`) is a
transaction: it costs gas, is signed by the owner, and emits `ValueChanged`.
## Needs / depends on

Foundry installed locally. Testnet deploy only if a funded testnet wallet is available.

## How to run

```bash
forge test --match-path "test/01-foundry-setup/*" -vv
```
