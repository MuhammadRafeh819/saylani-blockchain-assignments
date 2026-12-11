// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {EIP191Verifier} from "../../src/09-eip191/EIP191Verifier.sol";

contract DeployEIP191Verifier is Script {
    function run() external returns (EIP191Verifier) {
        vm.startBroadcast();
        EIP191Verifier verifier = new EIP191Verifier();
        vm.stopBroadcast();
        return verifier;
    }
}
