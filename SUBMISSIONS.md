# Portal submission tracker

One entry per portal assignment. Description is written from the finished folder README,
approved by Muhammad Rafeh, then submitted on the portal.

**ALL 17 SUBMITTED 2026-12-11** — portal shows 0 pending / 17 submitted (awaiting grade) / 0 graded. Repo: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments

## 1. Foundry Setup

- Portal title: Foundry Setup
- Folder: `src/01-foundry-setup/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): Foundry project setup in a shared monorepo. SimpleStorage contract (src/01-foundry-setup/) stores a value, only the owner can update it, and it emits ValueChanged. Deployed locally on Anvil with a Forge script and verified with Cast: retrieve() returned 7, after store(42) it returned 42. 3 Foundry tests pass, including a non-owner revert test. See src/01-foundry-setup/README.md for commands and evidence.
- Submitted: yes — 2026-12-11, awaiting grade

## 2. Testing

- Portal title: Testing
- Folder: `src/02-testing/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): Foundry testing demonstration with a Counter contract (src/02-testing/). Tests cover a setUp fixture, happy-path increment/decrement with event checks, vm.expectRevert on decrement at zero, and two fuzz tests (256 runs each). All 6 tests pass with forge test. See test/02-testing/Counter.t.sol.
- Submitted: yes — 2026-12-11, awaiting grade

## 3. Fund Me

- Portal title: Fund Me
- Folder: `src/03-fund-me/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): FundMe contract (src/03-fund-me/) accepts ETH contributions worth at least $5 using a Chainlink-style AggregatorV3 price feed (mock feed at $2,000/ETH for local testing), records each funder's amount, and lets only the owner withdraw. 7 tests pass: below-minimum funding reverts, contributions are recorded, non-owner withdraw reverts, owner withdraw drains and resets funders.
- Submitted: yes — 2026-12-11, awaiting grade

## 4. ERC-20 Token

- Portal title: ERC-20 Token
- Folder: `src/04-erc20-token/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): ERC-20 token MyToken/MTK (src/04-erc20-token/) built with OpenZeppelin, 1,000,000 initial supply to the deployer. Tests show transfers between two wallets, approve of a 30 MTK allowance, transferFrom of 25 MTK leaving 5 MTK allowance, and reverts above allowance/balance. All 5 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 5. ERC-721 NFT

- Portal title: ERC-721 NFT
- Folder: `src/05-erc721-nft/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): ERC-721 NFT collection MyNFT (src/05-erc721-nft/) built with OpenZeppelin. Minted token IDs 1 and 2, transferred token 1 to another wallet, and verified ownership with ownerOf for both tokens. Tests also cover non-owner mint and stranger transfer reverts. All 5 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 6. MultiSigWallet

- Portal title: MultiSigWallet
- Folder: `src/06-multisig-wallet/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): 2-of-3 multisignature wallet (src/06-multisig-wallet/). Owners submit payment transactions and approve them; execution requires 2 distinct owner approvals. Tests prove one approval is insufficient, two approvals execute a 1 ETH payment, the same transaction cannot execute twice, double-approval and non-owner actions revert, and revoking an approval drops below threshold. All 6 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 7. Low level call

- Portal title: Low level call
- Folder: `src/07-low-level-call/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): Low-level call() demonstration (src/07-low-level-call/): contract A calls contract B's setValue via call(), checks the success flag, and decodes the returned uint256 with abi.decode. Tests show B's storage updated (21) with A as msg.sender, returned value 42, and that calling a reverting function returns success=false instead of reverting A. Both tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 8. Delegated Call

- Portal title: Delegated Call
- Folder: `src/08-delegated-call/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): delegatecall() demonstration (src/08-delegated-call/) with matching storage layouts. Contract A runs contract B's setValue code in A's context: A's stored value becomes 99 while B's stays 0, and the delegated code sees the original user as msg.sender. README explains the storage-layout risk. Both tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 9. EIP-191

- Portal title: EIP-191
- Folder: `src/09-eip191/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): EIP-191 signed message verification (src/09-eip191/): a plain-text message is signed with the personal-sign prefix and the signer is recovered on-chain with ECDSA. Tests show the valid signature recovers the exact signer, and changing one word in the message makes verification fail. Both tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 10. EIP-712

- Portal title: EIP-712
- Folder: `src/10-eip712/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): EIP-712 typed structured data (src/10-eip712/): Payment(recipient, amount) signed with a domain separator binding the chain ID and verifying contract. Tests show valid signature verification, failure when amount or recipient changes, and failure on a different verifier contract (replay protection). All 4 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 11. EIP-3009

- Portal title: EIP-3009
- Folder: `src/11-eip3009/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): EIP-3009 transferWithAuthorization (src/11-eip3009/): the token holder signs an authorization with recipient, amount, validity window and unique nonce; a separate relayer submits it and pays gas. Tests prove the transfer works, replaying the same nonce reverts, expired authorization reverts, and wrong signer reverts. All 4 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 12. Wrapped Ethereum

- Portal title: Wrapped Ethereum
- Folder: `src/12-wrapped-ethereum/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): Wrapped Ethereum WETH (src/12-wrapped-ethereum/): deposit ETH to mint WETH 1:1, withdraw burns WETH and returns the same ETH amount. Tests cover deposit, partial withdrawal, the totalSupply == ETH held invariant, over-withdrawal revert, and wrapping via plain ETH transfer. All 4 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 13. UUPS Proxy

- Portal title: UUPS Proxy
- Folder: `src/13-uups-proxy/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): UUPS upgradeable proxy (src/13-uups-proxy/): CounterV1 deployed behind an ERC1967 proxy, value set through the proxy, then upgraded to CounterV2 which adds increment/decrement. Tests prove the same proxy address keeps the old value (42) after upgrade, the new functions work, non-owner upgrade reverts, and the implementation cannot be initialized directly. All 5 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 14. Stable Coin

- Portal title: Stable Coin
- Folder: `src/14-stable-coin/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): Collateral-backed stablecoin following the Patrick Collins project (src/14-stable-coin/): deposit collateral valued by a Chainlink-style price feed (mock at $2,000/ETH locally), mint DSC with a 50% liquidation threshold. Tests show health factor 2.0 after minting $5,000 against $20,000 collateral, a price drop to $800 lowering health to 0.8, and liquidation seizing collateral plus 10% bonus. All 6 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 15. Custom Stable Coin UUPS

- Portal title: Custom Stable Coin UUPS
- Folder: `src/15-custom-stable-coin-uups/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): Custom stablecoin with UUPS upgrade and mint fee (src/15-custom-stable-coin-uups/): V1 engine behind a proxy mints fee-free and a borrower position is opened; upgrading to V2 introduces a flat $1 fee per mint paid in DSC to the treasury. Tests prove proxy address, collateral and debt are preserved across the upgrade, and the next mint sends exactly $1 to treasury while the minter receives the rest. All 5 tests pass.
- Submitted: yes — 2026-12-11, awaiting grade

## 16. Chain Link CCIP

- Portal title: Chain Link CCIP
- Folder: `src/16-chainlink-ccip/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): Chainlink CCIP token transfer contracts (src/16-chainlink-ccip/): a sender that builds a CCIP EVM2AnyMessage, pays the router fee in native token and returns the messageId, and a receiver that only the CCIP router can call and which forwards received tokens to the beneficiary. Local tests with a mock CCIP router (same interface as Chainlink's) cover fee payment/refund, insufficient-fee revert, simulated delivery, and router-only receive. All 4 local tests pass; live two-testnet transfer evidence will be added to the README after running it with faucet funds.
- Submitted: yes — 2026-12-11, awaiting grade

## 17. Custom CCIP

- Portal title: Custom CCIP
- Folder: `src/17-custom-ccip/`
- Repo URL: https://github.com/MuhammadRafeh819/saylani-blockchain-assignments
- Description (submitted 2026-12-11): Custom cross-chain bridge without Chainlink (src/17-custom-ccip/): tokens are burned on the source chain with a unique transferId, an authorized backend relayer confirms the burn and mints the matching amount on the destination chain, and each transferId can be processed only once. Local tests cover burn-to-mint flow, replay protection, unauthorized relayer revert, and unique transfer IDs. All 5 local tests pass; live two-testnet evidence will be added after deployment. Relayer flow and trust assumptions are documented in RELAYER.md.
- Submitted: yes — 2026-12-11, awaiting grade
