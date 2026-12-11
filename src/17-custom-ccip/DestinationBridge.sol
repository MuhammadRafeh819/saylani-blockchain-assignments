// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {BridgeToken} from "./BridgeToken.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title DestinationBridge
/// @notice Assignment 17 (destination chain): the authorized backend
///         relayer, after confirming the source-chain burn, mints the
///         matching amount here. Each transferId is processed once only.
contract DestinationBridge is Ownable {
    error DestBridge__NotRelayer();
    error DestBridge__AlreadyProcessed();
    error DestBridge__ZeroAmount();

    event TransferCompleted(bytes32 indexed transferId, address indexed recipient, uint256 amount);

    BridgeToken public immutable token;
    address public relayer;
    mapping(bytes32 => bool) public processedTransfers;

    constructor(address tokenAddress, address relayer_) Ownable(msg.sender) {
        token = BridgeToken(tokenAddress);
        relayer = relayer_;
    }

    function setRelayer(address newRelayer) external onlyOwner {
        relayer = newRelayer;
    }

    /// @notice Called by the relayer once the source burn is confirmed.
    function bridgeIn(bytes32 transferId, address recipient, uint256 amount) external {
        if (msg.sender != relayer) revert DestBridge__NotRelayer();
        if (amount == 0) revert DestBridge__ZeroAmount();
        if (processedTransfers[transferId]) revert DestBridge__AlreadyProcessed();

        // Mark processed BEFORE minting: replay is impossible.
        processedTransfers[transferId] = true;
        token.mint(recipient, amount);
        emit TransferCompleted(transferId, recipient, amount);
    }
}
