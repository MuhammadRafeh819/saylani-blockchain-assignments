// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {DecentralizedStableCoin} from "../../src/14-stable-coin/DecentralizedStableCoin.sol";
import {DSCEngine} from "../../src/14-stable-coin/DSCEngine.sol";
import {MockCollateral} from "../../src/14-stable-coin/MockCollateral.sol";
import {MockV3Aggregator} from "../../src/03-fund-me/MockV3Aggregator.sol";

/// @notice Local deployment with mock collateral + mock price feed ($2,000).
///         On a real network use WETH and Chainlink's ETH/USD feed instead.
contract DeployDSC is Script {
    function run() external returns (DecentralizedStableCoin, DSCEngine) {
        vm.startBroadcast();
        MockV3Aggregator feed = new MockV3Aggregator(8, 2000e8);
        MockCollateral collateral = new MockCollateral();
        DecentralizedStableCoin dsc = new DecentralizedStableCoin();
        DSCEngine engine = new DSCEngine(address(dsc), address(collateral), address(feed));
        dsc.transferOwnership(address(engine));
        vm.stopBroadcast();
        return (dsc, engine);
    }
}
