// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {StablecoinEngineV1} from "./StablecoinEngineV1.sol";

/// @title StablecoinEngineV2
/// @notice V2 upgrade: introduces a flat $1 fee per successful mint, sent
///         to the treasury in DSC. Inherits V1 storage layout and appends
///         `treasury` after it, so existing collateral/debt are preserved.
contract StablecoinEngineV2 is StablecoinEngineV1 {
    error EngineV2__MintTooSmallForFee();

    uint256 public constant MINT_FEE = 1 ether; // $1 in DSC (18 decimals)
    address public treasury;

    /// @notice Runs once during the upgrade (reinitializer version 2).
    function initializeV2(address treasury_) external reinitializer(2) {
        treasury = treasury_;
    }

    /// @notice V2 mint: debt increases by `amount`, treasury receives $1 DSC,
    ///         minter receives amount - $1.
    function mintDsc(uint256 amount) external override {
        if (amount <= MINT_FEE) revert EngineV2__MintTooSmallForFee();
        _mintDsc(amount, MINT_FEE, treasury);
    }

    function version() external pure override returns (uint256) {
        return 2;
    }
}
