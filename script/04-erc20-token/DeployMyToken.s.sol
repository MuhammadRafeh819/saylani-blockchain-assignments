// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {MyToken} from "../../src/04-erc20-token/MyToken.sol";

contract DeployMyToken is Script {
    function run() external returns (MyToken) {
        vm.startBroadcast();
        MyToken token = new MyToken(1_000_000 ether);
        vm.stopBroadcast();
        return token;
    }
}
