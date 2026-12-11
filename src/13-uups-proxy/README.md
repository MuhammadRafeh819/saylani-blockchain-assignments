# UUPS Proxy

- Portal assignment: **UUPS Proxy**
- PDF reference: PDF #16
- Batch: C - Advanced
- Status: DONE locally — 5 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Deploy counter behind UUPS proxy, set value through proxy, upgrade to V2 adding a function, same proxy address keeps old value and exposes new function.

## Contracts to build

- `CounterV1.sol (UUPSUpgradeable, initializer)`
- `CounterV2.sol (adds e.g. increment/decrement)`
- `Deploy + upgrade scripts`

## Tests required

- [x] Set value via proxy
- [x] Upgrade via proxy
- [x] Value preserved after upgrade
- [x] New V2 function works via same proxy address
- [x] Non-owner upgrade reverts
- [x] Implementation cannot be initialized directly

## Evidence to record here (only after really running it)

`forge test --match-path "test/13-uups-proxy/*" -vv` — 5 passed:
- counter deployed behind ERC1967 UUPS proxy, initialized to 7, set to 42 through proxy
- upgraded to CounterV2: same proxy address, value still 42, new increment/decrement work, version() = 2
- non-owner upgrade reverts (_authorizeUpgrade is onlyOwner)
- implementation cannot be initialized directly; proxy cannot be initialized twice

Proxy holds storage + address; implementation holds code. initialize() replaces
the constructor because the constructor runs on the implementation, not the proxy.
## Needs / depends on

OpenZeppelin upgradeable contracts. Builds on 08 delegatecall understanding.

## How to run

```bash
forge test --match-path "test/13-uups-proxy/*" -vv
```
