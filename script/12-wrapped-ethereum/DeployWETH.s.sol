// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {WETH} from "../../src/12-wrapped-ethereum/WETH.sol";

contract DeployWETH is Script {
    function run() external returns (WETH) {
        vm.startBroadcast();
        WETH weth = new WETH();
        vm.stopBroadcast();
        return weth;
    }
}
