// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MyToken} from "../../src/04-erc20-token/MyToken.sol";

contract MyTokenTest is Test {
    MyToken internal token;
    address internal alice = makeAddr("alice");
    address internal bob = makeAddr("bob");
    address internal spender = makeAddr("spender");

    uint256 internal constant INITIAL_SUPPLY = 1_000_000 ether;

    function setUp() public {
        token = new MyToken(INITIAL_SUPPLY);
    }

    function testInitialSupplyGoesToDeployer() public view {
        assertEq(token.totalSupply(), INITIAL_SUPPLY);
        assertEq(token.balanceOf(address(this)), INITIAL_SUPPLY);
        assertEq(token.name(), "MyToken");
        assertEq(token.symbol(), "MTK");
    }

    function testTransferBetweenWallets() public {
        token.transfer(alice, 100 ether);
        assertEq(token.balanceOf(alice), 100 ether);

        vm.prank(alice);
        token.transfer(bob, 40 ether);
        assertEq(token.balanceOf(alice), 60 ether);
        assertEq(token.balanceOf(bob), 40 ether);
    }

    function testApproveAndTransferFromWithinAllowance() public {
        token.transfer(alice, 100 ether);

        // Alice allows spender to move at most 30 MTK of her tokens.
        vm.prank(alice);
        token.approve(spender, 30 ether);
        assertEq(token.allowance(alice, spender), 30 ether);

        vm.prank(spender);
        token.transferFrom(alice, bob, 25 ether);

        assertEq(token.balanceOf(alice), 75 ether);
        assertEq(token.balanceOf(bob), 25 ether);
        assertEq(token.allowance(alice, spender), 5 ether);
    }

    function testTransferFromAboveAllowanceReverts() public {
        token.transfer(alice, 100 ether);
        vm.prank(alice);
        token.approve(spender, 30 ether);

        vm.prank(spender);
        vm.expectRevert();
        token.transferFrom(alice, bob, 31 ether);
    }

    function testTransferMoreThanBalanceReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        token.transfer(bob, 1 ether);
    }
}
