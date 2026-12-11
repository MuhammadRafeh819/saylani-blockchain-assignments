// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {TransferWithAuthorizationToken} from "../../src/11-eip3009/TransferWithAuthorizationToken.sol";

contract DeployTransferWithAuthorizationToken is Script {
    function run() external returns (TransferWithAuthorizationToken) {
        vm.startBroadcast();
        TransferWithAuthorizationToken token = new TransferWithAuthorizationToken(1_000_000 ether);
        vm.stopBroadcast();
        return token;
    }
}
