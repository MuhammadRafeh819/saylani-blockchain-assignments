# ERC-721 NFT

- Portal assignment: **ERC-721 NFT**
- PDF reference: PDF #5
- Batch: A - Foundation
- Status: DONE locally — 5 tests passed (2026-12-11). Not yet pushed/submitted.

## Objective

Mint two NFTs with distinct token IDs, transfer one, use ownerOf to show ownership after.

## Contracts to build

- `MyNFT.sol (OpenZeppelin ERC721)`

## Tests required

- [x] Mint token 1 and 2 to owner
- [x] ownerOf(1), ownerOf(2) correct
- [x] After transfer, ownerOf changes for transferred token only
- [x] Non-owner transfer reverts

## Evidence to record here (only after really running it)

`forge test --match-path "test/05-erc721-nft/*" -vv` — 5 passed:
- minted token IDs 1 and 2 to the same wallet, ownerOf shows that wallet for both
- transferred token 1 to a second wallet: ownerOf(1) = second wallet, ownerOf(2) unchanged
- non-owner mint reverts; stranger transfer reverts; ownerOf(999) reverts
## Needs / depends on

OpenZeppelin contracts dependency.

## How to run

```bash
forge test --match-path "test/05-erc721-nft/*" -vv
```
