// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title DecentralizedStableCoin (DSC)
/// @notice Dollar-targeting stablecoin. Only the owner (the DSCEngine)
///         can mint and burn, so supply is always backed by collateral
///         locked in the engine.
contract DecentralizedStableCoin is ERC20, Ownable {
    error DSC__ZeroAmount();
    error DSC__BurnAmountExceedsBalance();

    constructor() ERC20("DecentralizedStableCoin", "DSC") Ownable(msg.sender) {}

    function mint(address to, uint256 amount) external onlyOwner returns (bool) {
        if (amount == 0) revert DSC__ZeroAmount();
        _mint(to, amount);
        return true;
    }

    /// @notice Burns DSC held by the caller (the engine first collects the
    ///         tokens from the user, then burns them).
    function burn(uint256 amount) external onlyOwner {
        if (amount == 0) revert DSC__ZeroAmount();
        if (balanceOf(msg.sender) < amount) revert DSC__BurnAmountExceedsBalance();
        _burn(msg.sender, amount);
    }
}
