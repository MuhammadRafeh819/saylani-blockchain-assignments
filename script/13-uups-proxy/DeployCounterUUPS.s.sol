// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {CounterV1} from "../../src/13-uups-proxy/CounterV1.sol";

contract DeployCounterUUPS is Script {
    function run() external returns (address proxy) {
        vm.startBroadcast();
        CounterV1 implementation = new CounterV1();
        bytes memory initData = abi.encodeCall(CounterV1.initialize, (msg.sender, 7));
        ERC1967Proxy erc1967Proxy = new ERC1967Proxy(address(implementation), initData);
        vm.stopBroadcast();
        return address(erc1967Proxy);
    }
}
