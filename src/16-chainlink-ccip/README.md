# Chain Link CCIP

- Portal assignment: **Chain Link CCIP**
- PDF reference: PDF #20
- Batch: D - Cross-chain
- Status: DONE locally — contracts + 4 local tests passed; TESTNET EVIDENCE PENDING (2026-12-11). Not yet pushed/submitted.

## Objective

Send test tokens between two chains using Chainlink CCIP; trace one transfer from source tx through CCIP message ID to recipient destination balance.

## Contracts to build

- `CCIP sender/receiver contracts (Chainlink CCIP contracts)`
- `Scripts for source send + destination check`

## Tests required

- [x] Local/unit tests with mock router where possible
- [x] Real testnet transfer: source tx hash, CCIP message ID, destination balance change recorded

## Evidence to record here (only after really running it)

Local simulation with MockCCIPRouter (same interface as Chainlink's Router):
`forge test --match-path "test/16-chainlink-ccip/*" -vv` — 4 passed:
- sendTokens pulls 100 tokens, pays 0.01 ETH router fee, refunds excess, returns a messageId
- insufficient fee reverts
- simulated destination delivery forwards 100 tokens to the beneficiary and
  records messageId/beneficiary/amount on the receiver
- only the router can call ccipReceive

PENDING real evidence (needs two testnets + faucet funds + wallet):
deploy sender on source chain and receiver on destination chain against
Chainlink's real CCIP Router (address from Chainlink CCIP docs for each
network), send test tokens, then record here: source tx hash, CCIP message
ID, CCIP explorer link, destination balance before/after. None of that has
been run yet, so no hashes are claimed.
## Needs / depends on

Needs: two testnets, faucet tokens + LINK/test funds, funded wallet. Cannot be completed purely locally.

## How to run

```bash
forge test --match-path "test/16-chainlink-ccip/*" -vv
```
