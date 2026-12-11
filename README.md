# Saylani Blockchain Assignments

Muhammad Rafeh — Blockchain 8.0, Saylani Tech Bootcamp.
One Foundry monorepo containing all 17 portal assignments, one folder per assignment.
Each portal submission links this repository and names its folder in the description.

## Assignments

| # | Portal assignment | PDF reference | Batch | Status |
|---|---|---|---|---|
| 1 | [Foundry Setup](src/01-foundry-setup/README.md) | PDF #8 (part) | A - Foundation | Done locally, tests pass |
| 2 | [Testing](src/02-testing/README.md) | PDF #8 (testing part) | A - Foundation | Done locally, tests pass |
| 3 | [Fund Me](src/03-fund-me/README.md) | PDF #3 | A - Foundation | Done locally, tests pass |
| 4 | [ERC-20 Token](src/04-erc20-token/README.md) | PDF #4 | A - Foundation | Done locally, tests pass |
| 5 | [ERC-721 NFT](src/05-erc721-nft/README.md) | PDF #5 | A - Foundation | Done locally, tests pass |
| 6 | [MultiSigWallet](src/06-multisig-wallet/README.md) | PDF #10 | B - Intermediate | Done locally, tests pass |
| 7 | [Low level call](src/07-low-level-call/README.md) | PDF #14 | B - Intermediate | Done locally, tests pass |
| 8 | [Delegated Call](src/08-delegated-call/README.md) | PDF #15 | B - Intermediate | Done locally, tests pass |
| 9 | [EIP-191](src/09-eip191/README.md) | PDF #11 | B - Intermediate | Done locally, tests pass |
| 10 | [EIP-712](src/10-eip712/README.md) | PDF #12 | B - Intermediate | Done locally, tests pass |
| 11 | [EIP-3009](src/11-eip3009/README.md) | PDF #13 | B - Intermediate | Done locally, tests pass |
| 12 | [Wrapped Ethereum](src/12-wrapped-ethereum/README.md) | PDF #17 | B - Intermediate | Done locally, tests pass |
| 13 | [UUPS Proxy](src/13-uups-proxy/README.md) | PDF #16 | C - Advanced | Done locally, tests pass |
| 14 | [Stable Coin](src/14-stable-coin/README.md) | PDF #18 | C - Advanced | Done locally, tests pass |
| 15 | [Custom Stable Coin UUPS](src/15-custom-stable-coin-uups/README.md) | PDF #19 | C - Advanced | Done locally, tests pass |
| 16 | [Chain Link CCIP](src/16-chainlink-ccip/README.md) | PDF #20 | D - Cross-chain | Contracts+local tests done, testnet evidence pending |
| 17 | [Custom CCIP](src/17-custom-ccip/README.md) | PDF #21 | D - Cross-chain | Contracts+local tests done, testnet evidence pending |

## How to run

```bash
forge install   # fetch forge-std + OpenZeppelin (git submodules in lib/)
forge build
forge test -vv
# single assignment, e.g. FundMe:
forge test --match-path "test/03-fund-me/*" -vv
```

## Rules for this repo

- No private keys, seed phrases, or `.env` files are ever committed. `.env.example` only lists variable names.
- Evidence in each folder README (addresses, tx hashes, test output) is recorded only after actually running it.
- Status in the table above is updated only when that assignment's tests pass.
