// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title DelegateCaller
/// @notice Assignment 08: contract A runs B's code with delegatecall().
/// @dev delegatecall executes B's code in A's context:
///      - storage writes land in A, not B
///      - msg.sender stays the original caller (not A)
///      - address(this) is A
///      The first two storage slots MUST match B's layout, otherwise B's code
///      would overwrite the wrong variables in A (a classic proxy bug).
contract DelegateCaller {
    error DelegateCaller__DelegateCallFailed();

    uint256 public storedValue; // slot 0 - matches DelegateLogic
    address public lastSender; // slot 1 - matches DelegateLogic
    address public immutable logic; // slot 2 - only in A, B never touches it

    constructor(address logic_) {
        logic = logic_;
    }

    function delegateSetValue(uint256 newValue) external {
        bytes memory payload = abi.encodeWithSignature("setValue(uint256)", newValue);
        (bool success,) = logic.delegatecall(payload);
        if (!success) revert DelegateCaller__DelegateCallFailed();
    }
}
