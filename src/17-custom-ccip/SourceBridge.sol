// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {BridgeToken} from "./BridgeToken.sol";

/// @title SourceBridge
/// @notice Assignment 17 (source chain): burn tokens here and emit an event
///         the authorized relayer watches. Each transfer gets a unique ID.
contract SourceBridge {
    error SourceBridge__ZeroAmount();

    event TransferInitiated(
        bytes32 indexed transferId,
        address indexed sender,
        address indexed recipient,
        uint256 amount,
        uint256 destinationChainId
    );

    BridgeToken public immutable token;
    uint256 private s_nonce;

    constructor(address tokenAddress) {
        token = BridgeToken(tokenAddress);
    }

    /// @notice Burn `amount` of the caller's tokens for minting on the
    ///         destination chain to `recipient`.
    function bridgeOut(address recipient, uint256 amount, uint256 destinationChainId)
        external
        returns (bytes32 transferId)
    {
        if (amount == 0) revert SourceBridge__ZeroAmount();
        token.burn(msg.sender, amount);
        transferId = keccak256(abi.encode(block.chainid, address(this), msg.sender, recipient, amount, s_nonce++));
        emit TransferInitiated(transferId, msg.sender, recipient, amount, destinationChainId);
    }
}
