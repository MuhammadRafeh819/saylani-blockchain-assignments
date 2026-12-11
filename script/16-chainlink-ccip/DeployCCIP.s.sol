// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {CCIPTokenSender} from "../../src/16-chainlink-ccip/CCIPTokenSender.sol";
import {CCIPTokenReceiver} from "../../src/16-chainlink-ccip/CCIPTokenReceiver.sol";

/// @notice Deploy sender OR receiver against the real Chainlink CCIP Router.
///         Set CCIP_ROUTER in .env to the router address for the chain you
///         are deploying to (verify it in Chainlink's CCIP docs for that
///         network before broadcasting). Deploy the sender on the source
///         chain and the receiver on the destination chain.
contract DeployCCIP is Script {
    function run() external returns (CCIPTokenSender, CCIPTokenReceiver) {
        address router = vm.envAddress("CCIP_ROUTER");
        vm.startBroadcast();
        CCIPTokenSender sender = new CCIPTokenSender(router);
        CCIPTokenReceiver receiver = new CCIPTokenReceiver(router);
        vm.stopBroadcast();
        return (sender, receiver);
    }
}
