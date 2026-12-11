# Custom CCIP

- Portal assignment: **Custom CCIP**
- PDF reference: PDF #21
- Batch: D - Cross-chain
- Status: DONE locally — contracts + 5 local tests passed; TESTNET EVIDENCE PENDING (2026-12-11). Not yet pushed/submitted.

## Objective

Testnet bridge without Chainlink: burn on source, authorized backend relayer relays confirmed transfer, mint matching amount on destination; transfer IDs processed once only.

## Contracts to build

- `BridgeToken (burn/mint roles)`
- `Source bridge + destination bridge contracts`
- `Relayer script/backend (authorized signer)`

## Tests required

- [x] Burn on source emits transfer ID
- [x] Relayer mints same amount on destination
- [x] Same transfer ID replay reverts / is ignored
- [x] Unauthorized relayer cannot mint

## Evidence to record here (only after really running it)

Local two-chain simulation in one EVM:
`forge test --match-path "test/17-custom-ccip/*" -vv` — 5 passed:
- burn 250 BRG on source, authorized relayer mints 250 BRG on destination
- same transferId processed twice reverts (minted exactly once)
- unauthorized relayer cannot mint
- each bridgeOut gets a unique transferId; zero amount reverts

See RELAYER.md for the backend relayer flow and its trust assumption.

PENDING real evidence (needs two testnets + faucet funds + relayer wallet):
deploy token+bridges on both chains, burn on source, relay, mint on
destination, then record source tx hash, transferId, destination tx hash
and balances here. Not run yet, so no hashes are claimed.
## Needs / depends on

Needs two testnets + relayer key management. Builds on 04 + signatures (09/10).

## How to run

```bash
forge test --match-path "test/17-custom-ccip/*" -vv
```
