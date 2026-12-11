# Plan — 17 portal assignments

Portal checked 2026-12-11: 17 pending, 0 submitted, 0 graded, no deadlines shown.
Every submission = GitHub repo URL + description only (no file/tx upload fields),
so all evidence lives in this repo's READMEs.

## Strategy: one monorepo, not 17 repos

- One Foundry project; `src/`, `test/`, `script/` each have one numbered folder per assignment.
- Every portal submission uses the same repo URL; the description names the exact folder,
  e.g. "FundMe — see src/03-fund-me/ and test/03-fund-me/".
- Shared dependencies installed once: OpenZeppelin Contracts, OpenZeppelin Upgradeable, Chainlink (for 14/16).

## Order of work (dependency order, not portal order)

| # | Assignment | Folder | Batch | Needs / depends on |
|---|---|---|---|---|
| 1 | Foundry Setup | `src/01-foundry-setup/` | A - Foundation | Foundry installed locally. Testnet deploy only if a funded testnet wallet is available. |
| 2 | Testing | `src/02-testing/` | A - Foundation | Depends on 01. |
| 3 | Fund Me | `src/03-fund-me/` | A - Foundation | Depends on 01-02. Chainlink feed needs testnet/fork; mock works locally. |
| 4 | ERC-20 Token | `src/04-erc20-token/` | A - Foundation | OpenZeppelin contracts dependency. |
| 5 | ERC-721 NFT | `src/05-erc721-nft/` | A - Foundation | OpenZeppelin contracts dependency. |
| 6 | MultiSigWallet | `src/06-multisig-wallet/` | B - Intermediate | Depends on 02 testing skills. |
| 7 | Low level call | `src/07-low-level-call/` | B - Intermediate | None beyond Foundry. |
| 8 | Delegated Call | `src/08-delegated-call/` | B - Intermediate | Builds on 07. Layout mismatch = security bug; README must explain. |
| 9 | EIP-191 | `src/09-eip191/` | B - Intermediate | OpenZeppelin ECDSA/MessageHashUtils or manual ecrecover. |
| 10 | EIP-712 | `src/10-eip712/` | B - Intermediate | Builds on 09. |
| 11 | EIP-3009 | `src/11-eip3009/` | B - Intermediate | Builds on 04 + 10. |
| 12 | Wrapped Ethereum | `src/12-wrapped-ethereum/` | B - Intermediate | Builds on 04. |
| 13 | UUPS Proxy | `src/13-uups-proxy/` | C - Advanced | OpenZeppelin upgradeable contracts. Builds on 08 delegatecall understanding. |
| 14 | Stable Coin | `src/14-stable-coin/` | C - Advanced | Biggest single assignment. Mock feed locally; real Chainlink feed only on fork/testnet. |
| 15 | Custom Stable Coin UUPS | `src/15-custom-stable-coin-uups/` | C - Advanced | Builds on 13 + 14. Decide fee denomination: $1 in stablecoin vs collateral - document choice. |
| 16 | Chain Link CCIP | `src/16-chainlink-ccip/` | D - Cross-chain | Needs: two testnets, faucet tokens + LINK/test funds, funded wallet. Cannot be completed purely locally. |
| 17 | Custom CCIP | `src/17-custom-ccip/` | D - Cross-chain | Needs two testnets + relayer key management. Builds on 04 + signatures (09/10). |

## Batches

- **Batch A (01-05) Foundation:** Foundry setup, testing, FundMe, ERC-20, ERC-721. All local, no wallet funds needed.
- **Batch B (06-12) Intermediate:** MultiSig, call, delegatecall, EIP-191/712/3009, WETH. All local with mocks/vm.sign.
- **Batch C (13-15) Advanced:** UUPS proxy, stablecoin engine, stablecoin+UUPS fee upgrade. Local with mock price feeds.
- **Batch D (16-17) Cross-chain:** Chainlink CCIP + custom bridge. Real completion needs two testnets,
  faucet funds and a funded wallet; local mocks only prove contract logic, not a real cross-chain transfer.

## Per-assignment definition of done

1. Contract(s) in `src/<folder>/` compile with `forge build`.
2. Tests in `test/<folder>/` cover the cases listed in that folder's README and pass (`forge test`).
3. Folder README filled with: what was built, how to run, real test output, and any real
   deployment address/tx hash (only if actually deployed).
4. Portal description drafted in SUBMISSIONS.md from the finished README — never before tests pass.
5. Muhammad Rafeh reviews/runs it, pushes to GitHub, approves the exact description, then it is submitted.

## Honest-evidence rules

- No invented contract addresses, tx hashes, CCIP message IDs, or test results.
- If Batch D cannot run on real testnets (no faucet funds), submit the tested contracts and say
  clearly in the description what was tested locally vs on testnet.
- Private keys stay in a local `.env` (gitignored) or a hardware/extension wallet — never in the repo or chat.

## Open decisions before coding starts

1. Repo name on GitHub (suggested: `saylani-blockchain-assignments`) and public vs private
   (portal grader needs access — public is safest unless mentor says otherwise).
2. FundMe minimum: Chainlink price feed (needs fork/testnet) vs simple minimum-ETH locally.
3. Stablecoin fee in #15: $1 taken in stablecoin, collateral, or ETH — pick one and document it.
4. Batch D testnets + faucet availability (e.g. Sepolia + Amoy/Fuji) and which wallet pays gas.
