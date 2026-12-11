// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {CallTarget} from "../../src/07-low-level-call/CallTarget.sol";
import {LowLevelCaller} from "../../src/07-low-level-call/LowLevelCaller.sol";

contract DeployLowLevelCall is Script {
    function run() external returns (CallTarget, LowLevelCaller) {
        vm.startBroadcast();
        CallTarget target = new CallTarget();
        LowLevelCaller caller = new LowLevelCaller();
        vm.stopBroadcast();
        return (target, caller);
    }
}
