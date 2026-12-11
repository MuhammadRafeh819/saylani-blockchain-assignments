// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CounterV1} from "./CounterV1.sol";

/// @notice V2 adds increment()/decrement(). It inherits V1 so the storage
///         layout is preserved: existing `value` in the proxy stays valid.
contract CounterV2 is CounterV1 {
    function increment() external {
        value++;
    }

    function decrement() external {
        value--;
    }

    function version() external pure override returns (uint256) {
        return 2;
    }
}
