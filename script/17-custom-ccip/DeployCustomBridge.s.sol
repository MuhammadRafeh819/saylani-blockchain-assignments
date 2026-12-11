// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {BridgeToken} from "../../src/17-custom-ccip/BridgeToken.sol";
import {SourceBridge} from "../../src/17-custom-ccip/SourceBridge.sol";
import {DestinationBridge} from "../../src/17-custom-ccip/DestinationBridge.sol";

/// @notice Deploy on EACH chain: token + both bridges, then authorize the
///         bridges on the token. Set RELAYER in .env to the backend
///         relayer address that will call bridgeIn on the destination.
contract DeployCustomBridge is Script {
    function run() external returns (BridgeToken, SourceBridge, DestinationBridge) {
        address relayer = vm.envAddress("RELAYER");
        vm.startBroadcast();
        BridgeToken token = new BridgeToken("Bridge Token", "BRG");
        SourceBridge sourceBridge = new SourceBridge(address(token));
        DestinationBridge destBridge = new DestinationBridge(address(token), relayer);
        token.setBridge(address(sourceBridge), true);
        token.setBridge(address(destBridge), true);
        vm.stopBroadcast();
        return (token, sourceBridge, destBridge);
    }
}
