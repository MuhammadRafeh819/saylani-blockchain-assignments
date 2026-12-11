// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../../src/03-fund-me/FundMe.sol";
import {MockV3Aggregator} from "../../src/03-fund-me/MockV3Aggregator.sol";

/// @notice Local/Anvil deployment: deploys a mock ETH/USD feed ($2,000)
///         and FundMe pointing at it. On Sepolia, pass the real Chainlink
///         ETH/USD feed address to FundMe instead of deploying a mock.
contract DeployFundMe is Script {
    function run() external returns (FundMe, MockV3Aggregator) {
        vm.startBroadcast();
        MockV3Aggregator mockFeed = new MockV3Aggregator(8, 2000e8);
        FundMe fundMe = new FundMe(address(mockFeed));
        vm.stopBroadcast();
        return (fundMe, mockFeed);
    }
}
