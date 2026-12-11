// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {BridgeToken} from "../../src/17-custom-ccip/BridgeToken.sol";
import {SourceBridge} from "../../src/17-custom-ccip/SourceBridge.sol";
import {DestinationBridge} from "../../src/17-custom-ccip/DestinationBridge.sol";

/// @notice Simulates two chains in one EVM: a source token+bridge and a
///         destination token+bridge. The relayer step is the authorized
///         backend that watches TransferInitiated on the source chain.
contract CustomBridgeTest is Test {
    BridgeToken internal sourceToken;
    SourceBridge internal sourceBridge;
    BridgeToken internal destToken;
    DestinationBridge internal destBridge;

    address internal user = makeAddr("user");
    address internal recipient = makeAddr("recipient");
    address internal relayer = makeAddr("relayer");
    address internal stranger = makeAddr("stranger");

    function setUp() public {
        sourceToken = new BridgeToken("Bridge Token", "BRG");
        sourceBridge = new SourceBridge(address(sourceToken));
        sourceToken.setBridge(address(sourceBridge), true);

        destToken = new BridgeToken("Bridge Token", "BRG");
        destBridge = new DestinationBridge(address(destToken), relayer);
        destToken.setBridge(address(destBridge), true);

        // Give the user source-chain tokens through the bridge role for setup.
        sourceToken.setBridge(address(this), true);
        sourceToken.mint(user, 1000 ether);
        sourceToken.setBridge(address(this), false);
    }

    function testBurnOnSourceMintOnDestination() public {
        vm.prank(user);
        bytes32 transferId = sourceBridge.bridgeOut(recipient, 250 ether, 11155111); // e.g. Sepolia

        assertEq(sourceToken.balanceOf(user), 750 ether); // burned
        assertEq(sourceToken.totalSupply(), 750 ether);

        // Relayer confirms the burn and mints the matching amount.
        vm.prank(relayer);
        destBridge.bridgeIn(transferId, recipient, 250 ether);

        assertEq(destToken.balanceOf(recipient), 250 ether);
        assertTrue(destBridge.processedTransfers(transferId));
    }

    function testTransferIdCannotBeProcessedTwice() public {
        vm.prank(user);
        bytes32 transferId = sourceBridge.bridgeOut(recipient, 100 ether, 11155111);

        vm.startPrank(relayer);
        destBridge.bridgeIn(transferId, recipient, 100 ether);
        vm.expectRevert(DestinationBridge.DestBridge__AlreadyProcessed.selector);
        destBridge.bridgeIn(transferId, recipient, 100 ether);
        vm.stopPrank();

        assertEq(destToken.balanceOf(recipient), 100 ether); // minted once
    }

    function testUnauthorizedRelayerCannotMint() public {
        vm.prank(user);
        bytes32 transferId = sourceBridge.bridgeOut(recipient, 100 ether, 11155111);

        vm.prank(stranger);
        vm.expectRevert(DestinationBridge.DestBridge__NotRelayer.selector);
        destBridge.bridgeIn(transferId, recipient, 100 ether);
    }

    function testEachBridgeOutGetsUniqueTransferId() public {
        vm.startPrank(user);
        bytes32 first = sourceBridge.bridgeOut(recipient, 100 ether, 11155111);
        bytes32 second = sourceBridge.bridgeOut(recipient, 100 ether, 11155111);
        vm.stopPrank();
        assertTrue(first != second);
    }

    function testZeroAmountBridgeOutReverts() public {
        vm.prank(user);
        vm.expectRevert(SourceBridge.SourceBridge__ZeroAmount.selector);
        sourceBridge.bridgeOut(recipient, 0, 11155111);
    }
}
