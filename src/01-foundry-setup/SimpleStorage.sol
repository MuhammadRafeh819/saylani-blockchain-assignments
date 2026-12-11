// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title SimpleStorage
/// @notice Assignment 01 (Foundry Setup): store a value, update it, emit an event.
/// @dev Reading `retrieve()` is a free view call; `store()` sends a transaction
///      because it changes on-chain state and costs gas.
contract SimpleStorage {
    error SimpleStorage__NotOwner();

    event ValueChanged(uint256 oldValue, uint256 newValue, address indexed changedBy);

    address public immutable owner;
    uint256 private s_value;

    constructor(uint256 initialValue) {
        owner = msg.sender;
        s_value = initialValue;
    }

    function store(uint256 newValue) external {
        if (msg.sender != owner) revert SimpleStorage__NotOwner();
        uint256 oldValue = s_value;
        s_value = newValue;
        emit ValueChanged(oldValue, newValue, msg.sender);
    }

    function retrieve() external view returns (uint256) {
        return s_value;
    }
}
