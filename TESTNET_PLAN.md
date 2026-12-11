# Batch D testnet evidence plan (assignments 16 + 17)

Goal: real cross-chain evidence for Chainlink CCIP (16) and the custom
bridge (17), using the SAME two testnets and the same wallet funds for both.

- Source: **Ethereum Sepolia** (chain ID 11155111, CCIP chain selector 16015286601757825753)
- Destination: **Polygon Amoy** (chain ID 80002, CCIP chain selector 16281711391670634445)

Status: NOT run yet. No tx hashes exist. This plan is executed by Muhammad
Rafeh with his own wallet; private keys never go in chat, the repo, or .env
commits. Use a Foundry keystore account (`cast wallet import`).

## Verified network facts (checked 2026-12-11, Chainlink CCIP Directory)

| Item | Ethereum Sepolia | Polygon Amoy |
|---|---|---|
| CCIP Router | `0x0BF3dE8c5D3e8A2B34D2BEeB17ABfCeBaf363A59` | copy full address from the CCIP Directory Amoy page at deploy time; it must start `0x9C32` and end `84B2` |
| Chain selector | `16015286601757825753` | `16281711391670634445` |
| CCIP-BnM token | `0xFd57b4ddBf88a4e07fF4e34C487b99af2Fe82a05` | copy from CCIP Directory CCIP-BnM page (starts `0xcab`, ends `7E4`) |
| Gas token | Sepolia ETH | POL |
| Explorer | sepolia.etherscan.io | amoy.polygonscan.com |

Directory pages:
- https://docs.chain.link/ccip/directory/testnet/chain/ethereum-testnet-sepolia
- https://docs.chain.link/ccip/directory/testnet/chain/polygon-testnet-amoy
- https://docs.chain.link/ccip/directory/testnet/token/CCIP-BnM

Re-verify router/token addresses on those pages on the day you deploy.
Never use an address from a random tutorial.

## Step 0 — Wallet and funds (the only step Muse cannot do for you)

1. Create/import a testnet-only wallet in Foundry:
   `cast wallet import deployer --interactive`
   (Use a fresh wallet, not one holding mainnet funds.)
2. Get Sepolia ETH: Chainlink faucet (faucets.chain.link), Polygon faucet
   (also serves Sepolia), or Alchemy/QuickNode faucets. Note: several
   faucets require a small mainnet ETH balance or an account; Chainlink and
   Polygon faucets are the first tries. Target: **0.05–0.1 Sepolia ETH**
   (deploys + CCIP native fee + bridge burn).
3. Get Amoy POL: faucet.polygon.technology (Amoy → POL) or
   faucets.chain.link/polygon-amoy. Target: **0.5–1 POL**
   (receiver deploy + custom bridge deploy + relayer mint).
4. Get CCIP-BnM on Sepolia: call `drip(yourAddress)` on the Sepolia
   CCIP-BnM token (mints 1 CCIP-BnM per call), e.g. via Etherscan
   Write Contract, or:
   `cast send 0xFd57b4ddBf88a4e07fF4e34C487b99af2Fe82a05 "drip(address)" <YOUR_ADDRESS> --rpc-url $SEPOLIA_RPC_URL --account deployer`
5. RPC URLs: free public endpoints are fine (e.g. Sepolia public RPC,
   `https://polygon-amoy-bor-rpc.publicnode.com`). Put them in local `.env`
   as SEPOLIA_RPC_URL / AMOY_RPC_URL. Never commit `.env`.

## Step 1 — Assignment 17 first (custom bridge, cheaper, no CCIP fee)

Deploy on Sepolia AND on Amoy (same script, RELAYER = your wallet address;
a separate relayer wallet is more realistic but optional for the assignment):

```bash
RELAYER=<YOUR_ADDRESS> forge script script/17-custom-ccip/DeployCustomBridge.s.sol \
  --rpc-url $SEPOLIA_RPC_URL --account deployer --broadcast
RELAYER=<YOUR_ADDRESS> forge script script/17-custom-ccip/DeployCustomBridge.s.sol \
  --rpc-url $AMOY_RPC_URL --account deployer --broadcast
```

Record token/sourceBridge/destBridge addresses on both chains.
Bootstrap source tokens (owner temporarily authorizes itself, mints, removes):

```bash
cast send <SEPOLIA_TOKEN> "setBridge(address,bool)" <YOUR_ADDRESS> true  --rpc-url $SEPOLIA_RPC_URL --account deployer
cast send <SEPOLIA_TOKEN> "mint(address,uint256)" <YOUR_ADDRESS> 1000000000000000000000 --rpc-url $SEPOLIA_RPC_URL --account deployer
cast send <SEPOLIA_TOKEN> "setBridge(address,bool)" <YOUR_ADDRESS> false --rpc-url $SEPOLIA_RPC_URL --account deployer
```

Bridge out (burn 250 BRG on Sepolia), save the tx hash and the transferId
from the TransferInitiated event:

```bash
cast send <SEPOLIA_SOURCE_BRIDGE> "bridgeOut(address,uint256,uint256)" \
  <YOUR_ADDRESS> 250000000000000000000 80002 \
  --rpc-url $SEPOLIA_RPC_URL --account deployer
```

Relay (mint on Amoy) after the Sepolia tx confirms:

```bash
cast send <AMOY_DEST_BRIDGE> "bridgeIn(bytes32,address,uint256)" \
  <TRANSFER_ID> <YOUR_ADDRESS> 250000000000000000000 \
  --rpc-url $AMOY_RPC_URL --account deployer
```

Verify: Amoy token balanceOf(you) = 250 BRG; Sepolia balance dropped by 250.
Optional replay check: calling bridgeIn again with the same transferId must
revert (good extra evidence, costs a little POL).

## Step 2 — Assignment 16 (Chainlink CCIP, Sepolia -> Amoy)

Deploy receiver on Amoy, sender on Sepolia (script deploys both; the extra
contract on each chain is harmless, or deploy only the needed one):

```bash
CCIP_ROUTER=<AMOY_ROUTER_FROM_DIRECTORY> forge script script/16-chainlink-ccip/DeployCCIP.s.sol \
  --rpc-url $AMOY_RPC_URL --account deployer --broadcast
CCIP_ROUTER=0x0BF3dE8c5D3e8A2B34D2BEeB17ABfCeBaf363A59 forge script script/16-chainlink-ccip/DeployCCIP.s.sol \
  --rpc-url $SEPOLIA_RPC_URL --account deployer --broadcast
```

Send 0.1 CCIP-BnM. First approve the sender, then send with native fee
(attach e.g. 0.02 ETH; the contract refunds excess above the router fee):

```bash
cast send <SEPOLIA_CCIP_BNM> "approve(address,uint256)" <SENDER> 100000000000000000 \
  --rpc-url $SEPOLIA_RPC_URL --account deployer
cast send <SENDER> "sendTokens(uint64,address,address,address,uint256)" \
  16281711391670634445 <AMOY_RECEIVER> <YOUR_ADDRESS> <SEPOLIA_CCIP_BNM> 100000000000000000 \
  --value 0.02ether --rpc-url $SEPOLIA_RPC_URL --account deployer
```

Then:
1. Save the source tx hash; find the messageId in the TokensSent event.
2. Track it on the CCIP Explorer (ccip.chain.link) by tx hash/messageId.
   Delivery usually takes minutes, not seconds. Do not resend while pending.
3. After delivery, verify on Amoy: CCIP-BnM balanceOf(you) increased by 0.1,
   and receiver lastMessageId()/lastAmount() match.
4. If execution fails on destination, use CCIP Explorer manual execution
   instead of sending a second message.

Contract notes (already fixed locally): the receiver implements ERC-165
supportsInterface for IAny2EVMMessageReceiver (without it CCIP transfers
tokens but never calls ccipReceive), and the sender encodes
GenericExtraArgsV2 with 200k destination gas + out-of-order execution.

## Step 3 — Record evidence (only real values)

Fill this table in src/16-chainlink-ccip/README.md and
src/17-custom-ccip/README.md, then update SUBMISSIONS.md descriptions
(remove the "local only / will be added" wording):

| Evidence | 16 CCIP | 17 Custom bridge |
|---|---|---|
| Source tx hash + explorer link | | |
| Message / transfer ID | | |
| Destination tx hash + explorer link | | |
| Contract addresses (both chains) | | |
| Balance before / after (both chains) | | |
| CCIP Explorer link | | n/a |

## Risks / blockers to expect

- Faucet gates: some faucets need mainnet balance, GitHub/X login, or have
  daily caps. Start faucet claims early; they are the long pole.
- Wrong router/token address = lost test tokens and a failed message.
  Copy from the CCIP Directory on deploy day and sanity-check prefixes.
- CCIP lane/token-pool rate limits can delay or revert large amounts;
  0.1 CCIP-BnM is deliberately small.
- Destination execution can fail if receiver gas is too low; 200k is set,
  and manual execution is the recovery path.
- Relayer key (assignment 17) is trusted by design; keep it testnet-only.

## Order of operations summary

1. Faucets (Sepolia ETH, Amoy POL, CCIP-BnM drip).
2. Custom bridge deploys + burn/relay/mint (assignment 17 evidence).
3. CCIP receiver/sender deploys + 0.1 CCIP-BnM send + explorer tracking
   (assignment 16 evidence).
4. Fill evidence tables, update descriptions, then GitHub push + portal
   submission for all 17.
