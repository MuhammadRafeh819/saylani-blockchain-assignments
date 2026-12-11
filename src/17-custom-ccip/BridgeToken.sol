// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @notice Bridgeable token deployed on BOTH chains. Only authorized bridge
///         contracts may mint/burn, so total supply across chains stays
///         backed 1:1 by burns on the source chain.
contract BridgeToken is ERC20, Ownable {
    error BridgeToken__NotBridge();

    mapping(address => bool) public isBridge;

    constructor(string memory name_, string memory symbol_) ERC20(name_, symbol_) Ownable(msg.sender) {}

    modifier onlyBridge() {
        if (!isBridge[msg.sender]) revert BridgeToken__NotBridge();
        _;
    }

    function setBridge(address bridge, bool allowed) external onlyOwner {
        isBridge[bridge] = allowed;
    }

    function mint(address to, uint256 amount) external onlyBridge {
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external onlyBridge {
        _burn(from, amount);
    }
}
