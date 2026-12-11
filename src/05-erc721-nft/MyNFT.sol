// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title MyNFT
/// @notice Assignment 05: ERC-721 NFT collection. Each mint gets a distinct
///         token ID; ownerOf(tokenId) shows who owns each token.
contract MyNFT is ERC721, Ownable {
    uint256 private s_nextTokenId = 1;

    constructor() ERC721("MyNFT", "MNFT") Ownable(msg.sender) {}

    /// @notice Mint the next NFT to `to`. Returns the new token ID.
    function mint(address to) external onlyOwner returns (uint256 tokenId) {
        tokenId = s_nextTokenId++;
        _safeMint(to, tokenId);
    }

    function nextTokenId() external view returns (uint256) {
        return s_nextTokenId;
    }
}
