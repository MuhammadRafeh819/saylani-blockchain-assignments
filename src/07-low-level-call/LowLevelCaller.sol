// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title LowLevelCaller
/// @notice Assignment 07: contract A calls contract B with low-level call().
/// @dev Unlike a normal interface call, call() does NOT revert when B reverts.
///      It returns a success flag that MUST be checked, plus raw return bytes
///      that must be decoded manually with abi.decode.
contract LowLevelCaller {
    /// @notice Calls B.setValue(newValue) via call().
    /// @return success Whether the call succeeded.
    /// @return returnedValue The uint256 B returned (decoded from raw bytes),
    ///         or 0 if the call failed.
    function callSetValue(address target, uint256 newValue) external returns (bool success, uint256 returnedValue) {
        bytes memory payload = abi.encodeWithSignature("setValue(uint256)", newValue);
        bytes memory returnData;
        (success, returnData) = target.call(payload);
        if (success && returnData.length > 0) {
            returnedValue = abi.decode(returnData, (uint256));
        }
    }

    /// @notice Calls a function on B that always reverts. Shows that call()
    ///         reports failure through the flag instead of reverting A.
    function callFailingFunction(address target) external returns (bool success) {
        bytes memory payload = abi.encodeWithSignature("alwaysFails()");
        (success,) = target.call(payload);
    }
}
