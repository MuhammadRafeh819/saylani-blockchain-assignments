// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {DecentralizedStableCoin} from "../../src/14-stable-coin/DecentralizedStableCoin.sol";
import {MockCollateral} from "../../src/14-stable-coin/MockCollateral.sol";
import {MockV3Aggregator} from "../../src/03-fund-me/MockV3Aggregator.sol";
import {StablecoinEngineV1} from "../../src/15-custom-stable-coin-uups/StablecoinEngineV1.sol";

/// @notice Local V1 deployment behind a UUPS proxy (mock collateral/feed).
///         Upgrade to V2 with upgradeToAndCall + initializeV2(treasury).
contract DeployStablecoinUUPS is Script {
    function run() external returns (address proxy) {
        vm.startBroadcast();
        MockV3Aggregator feed = new MockV3Aggregator(8, 2000e8);
        MockCollateral collateral = new MockCollateral();
        DecentralizedStableCoin dsc = new DecentralizedStableCoin();
        StablecoinEngineV1 implementation = new StablecoinEngineV1();
        bytes memory initData = abi.encodeCall(
            StablecoinEngineV1.initialize, (msg.sender, address(dsc), address(collateral), address(feed))
        );
        ERC1967Proxy erc1967Proxy = new ERC1967Proxy(address(implementation), initData);
        dsc.transferOwnership(address(erc1967Proxy));
        vm.stopBroadcast();
        return address(erc1967Proxy);
    }
}
