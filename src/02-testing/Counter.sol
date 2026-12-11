// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title Counter
/// @notice Assignment 02 (Testing): small contract used to demonstrate
///         unit tests, revert tests and fuzz tests in Foundry.
contract Counter {
    error Counter__Underflow();

    event CountChanged(uint256 newCount);

    uint256 public count;

    function increment() external {
        count++;
        emit CountChanged(count);
    }

    function decrement() external {
        if (count == 0) revert Counter__Underflow();
        count--;
        emit CountChanged(count);
    }

    function setCount(uint256 newCount) external {
        count = newCount;
        emit CountChanged(count);
    }
}
