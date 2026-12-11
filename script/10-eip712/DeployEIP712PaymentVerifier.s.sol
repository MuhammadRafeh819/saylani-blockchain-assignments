// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {EIP712PaymentVerifier} from "../../src/10-eip712/EIP712PaymentVerifier.sol";

contract DeployEIP712PaymentVerifier is Script {
    function run() external returns (EIP712PaymentVerifier) {
        vm.startBroadcast();
        EIP712PaymentVerifier verifier = new EIP712PaymentVerifier();
        vm.stopBroadcast();
        return verifier;
    }
}
