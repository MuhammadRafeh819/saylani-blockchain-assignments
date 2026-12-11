// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {DelegateLogic} from "../../src/08-delegated-call/DelegateLogic.sol";
import {DelegateCaller} from "../../src/08-delegated-call/DelegateCaller.sol";

contract DeployDelegateCall is Script {
    function run() external returns (DelegateLogic, DelegateCaller) {
        vm.startBroadcast();
        DelegateLogic logic = new DelegateLogic();
        DelegateCaller caller = new DelegateCaller(address(logic));
        vm.stopBroadcast();
        return (logic, caller);
    }
}
