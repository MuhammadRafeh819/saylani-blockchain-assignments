// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice Contract B: holds the CODE. Its storage layout must match the
///         caller's layout for the slots the code touches:
///         slot 0 = storedValue, slot 1 = lastSender.
contract DelegateLogic {
    uint256 public storedValue; // slot 0
    address public lastSender; // slot 1

    function setValue(uint256 newValue) external {
        storedValue = newValue;
        lastSender = msg.sender;
    }
}
