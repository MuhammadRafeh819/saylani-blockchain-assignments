// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title MyToken
/// @notice Assignment 04: fungible ERC-20 token. Demonstrates transfer,
///         approve and transferFrom with a limited allowance.
contract MyToken is ERC20, Ownable {
    constructor(uint256 initialSupply) ERC20("MyToken", "MTK") Ownable(msg.sender) {
        _mint(msg.sender, initialSupply);
    }

    /// @notice Owner can mint more tokens (e.g. for class demonstrations).
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }
}
