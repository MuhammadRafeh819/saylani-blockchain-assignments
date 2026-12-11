// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {MyNFT} from "../../src/05-erc721-nft/MyNFT.sol";

contract DeployMyNFT is Script {
    function run() external returns (MyNFT) {
        vm.startBroadcast();
        MyNFT nft = new MyNFT();
        vm.stopBroadcast();
        return nft;
    }
}
