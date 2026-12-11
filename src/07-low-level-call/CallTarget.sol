// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice Contract B: the target of the low-level call.
contract CallTarget {
    uint256 public storedValue;
    address public lastCaller;

    function setValue(uint256 newValue) external returns (uint256) {
        storedValue = newValue;
        lastCaller = msg.sender;
        return newValue * 2;
    }

    function alwaysFails() external pure returns (uint256) {
        revert("CallTarget: always fails");
    }
}
