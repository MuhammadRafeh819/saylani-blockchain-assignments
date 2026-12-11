// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Client} from "../../src/16-chainlink-ccip/CCIPInterfaces.sol";
import {CCIPTokenSender} from "../../src/16-chainlink-ccip/CCIPTokenSender.sol";
import {CCIPTokenReceiver} from "../../src/16-chainlink-ccip/CCIPTokenReceiver.sol";
import {MockCCIPRouter} from "../../src/16-chainlink-ccip/MockCCIPRouter.sol";
import {MockCollateral} from "../../src/14-stable-coin/MockCollateral.sol";

/// @notice Local simulation of a CCIP token transfer with a mock router.
///         Real cross-chain evidence (source tx, CCIP message ID, destination
///         balance) requires two testnets and is recorded separately.
contract CCIPTest is Test {
    MockCCIPRouter internal router;
    CCIPTokenSender internal sender;
    CCIPTokenReceiver internal receiver;
    MockCollateral internal token;

    address internal user = makeAddr("user");
    address internal beneficiary = makeAddr("beneficiary");
    uint64 internal constant DEST_CHAIN_SELECTOR = 123456789; // mock selector

    function setUp() public {
        router = new MockCCIPRouter();
        sender = new CCIPTokenSender(address(router));
        receiver = new CCIPTokenReceiver(address(router));
        token = new MockCollateral();
        token.mint(user, 1000 ether);
        vm.deal(user, 10 ether);
    }

    function testSendTokensReturnsMessageIdAndPaysFee() public {
        vm.startPrank(user);
        token.approve(address(sender), 100 ether);
        uint256 balanceBefore = user.balance;
        bytes32 messageId = sender.sendTokens{value: 0.05 ether}(
            DEST_CHAIN_SELECTOR, address(receiver), beneficiary, address(token), 100 ether
        );
        vm.stopPrank();

        assertTrue(messageId != bytes32(0));
        assertEq(token.balanceOf(user), 900 ether);
        assertEq(token.balanceOf(address(router)), 100 ether); // pulled by router
        // Fee was 0.01 ETH; 0.04 excess refunded.
        assertEq(balanceBefore - user.balance, 0.01 ether);
    }

    function testInsufficientFeeReverts() public {
        vm.startPrank(user);
        token.approve(address(sender), 100 ether);
        vm.expectRevert();
        sender.sendTokens{value: 0.001 ether}(
            DEST_CHAIN_SELECTOR, address(receiver), beneficiary, address(token), 100 ether
        );
        vm.stopPrank();
    }

    function testSimulatedDeliveryForwardsTokensToBeneficiary() public {
        vm.startPrank(user);
        token.approve(address(sender), 100 ether);
        bytes32 messageId = sender.sendTokens{value: 0.01 ether}(
            DEST_CHAIN_SELECTOR, address(receiver), beneficiary, address(token), 100 ether
        );
        vm.stopPrank();

        // Simulate destination-chain delivery by the router.
        router.deliver(
            address(receiver), messageId, 987654321, user, abi.encode(beneficiary), address(token), 100 ether
        );

        assertEq(token.balanceOf(beneficiary), 100 ether);
        assertEq(receiver.lastMessageId(), messageId);
        assertEq(receiver.lastBeneficiary(), beneficiary);
        assertEq(receiver.lastAmount(), 100 ether);
    }

    function testOnlyRouterCanCallCcipReceive() public {
        Client.EVMTokenAmount[] memory amounts = new Client.EVMTokenAmount[](0);
        Client.Any2EVMMessage memory message = Client.Any2EVMMessage({
            messageId: bytes32(uint256(1)),
            sourceChainSelector: 1,
            sender: abi.encode(user),
            data: abi.encode(beneficiary),
            destTokenAmounts: amounts
        });
        vm.prank(user);
        vm.expectRevert(CCIPTokenReceiver.Receiver__OnlyRouter.selector);
        receiver.ccipReceive(message);
    }
}
