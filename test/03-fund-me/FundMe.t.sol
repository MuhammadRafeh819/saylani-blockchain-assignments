// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {FundMe} from "../../src/03-fund-me/FundMe.sol";
import {MockV3Aggregator} from "../../src/03-fund-me/MockV3Aggregator.sol";

contract FundMeTest is Test {
    FundMe internal fundMe;
    MockV3Aggregator internal mockFeed;

    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");

    uint256 internal constant SEND_VALUE = 0.1 ether; // $200 at $2,000/ETH
    uint256 internal constant STARTING_BALANCE = 10 ether;

    function setUp() public {
        // ETH = $2,000 with 8 feed decimals.
        mockFeed = new MockV3Aggregator(8, 2000e8);
        fundMe = new FundMe(address(mockFeed));
        vm.deal(alice, STARTING_BALANCE);
        vm.deal(bob, STARTING_BALANCE);
    }

    function testMinimumUsdIsFiveDollars() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsDeployer() public view {
        assertEq(fundMe.owner(), address(this));
    }

    function testFundBelowMinimumReverts() public {
        vm.prank(alice);
        vm.expectRevert(FundMe.FundMe__BelowMinimumUsd.selector);
        fundMe.fund{value: 0.001 ether}(); // $2 < $5
    }

    function testFundRecordsAmountAndFunder() public {
        vm.prank(alice);
        fundMe.fund{value: SEND_VALUE}();

        assertEq(fundMe.getAmountFunded(alice), SEND_VALUE);
        assertEq(fundMe.getFunder(0), alice);
        assertEq(address(fundMe).balance, SEND_VALUE);
    }

    function testFundingTwiceDoesNotDuplicateFunder() public {
        vm.startPrank(alice);
        fundMe.fund{value: SEND_VALUE}();
        fundMe.fund{value: SEND_VALUE}();
        vm.stopPrank();

        assertEq(fundMe.getAmountFunded(alice), SEND_VALUE * 2);
        assertEq(fundMe.getFundersCount(), 1);
    }

    function testNonOwnerWithdrawReverts() public {
        vm.prank(alice);
        fundMe.fund{value: SEND_VALUE}();

        vm.prank(alice);
        vm.expectRevert(FundMe.FundMe__NotOwner.selector);
        fundMe.withdraw();
    }

    function testOwnerWithdrawsEverythingAndResetsFunders() public {
        vm.prank(alice);
        fundMe.fund{value: SEND_VALUE}();
        vm.prank(bob);
        fundMe.fund{value: SEND_VALUE}();

        uint256 ownerBalanceBefore = address(this).balance;
        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
        assertEq(address(this).balance, ownerBalanceBefore + SEND_VALUE * 2);
        assertEq(fundMe.getAmountFunded(alice), 0);
        assertEq(fundMe.getAmountFunded(bob), 0);
        assertEq(fundMe.getFundersCount(), 0);
    }

    // Allow this test contract (the owner) to receive the withdrawal.
    receive() external payable {}
}
