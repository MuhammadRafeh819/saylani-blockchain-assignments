// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {WETH} from "../../src/12-wrapped-ethereum/WETH.sol";

contract WETHTest is Test {
    WETH internal weth;
    address internal alice = makeAddr("alice");

    function setUp() public {
        weth = new WETH();
        vm.deal(alice, 10 ether);
    }

    function testDepositMintsOneToOne() public {
        vm.prank(alice);
        weth.deposit{value: 3 ether}();

        assertEq(weth.balanceOf(alice), 3 ether);
        assertEq(weth.totalSupply(), 3 ether);
        assertEq(address(weth).balance, 3 ether);
        assertEq(alice.balance, 7 ether);
    }

    function testWithdrawPartBurnsAndReturnsEth() public {
        vm.startPrank(alice);
        weth.deposit{value: 3 ether}();
        weth.withdraw(1 ether);
        vm.stopPrank();

        assertEq(weth.balanceOf(alice), 2 ether);
        assertEq(alice.balance, 8 ether);
        // Invariant still holds: supply == ETH in contract.
        assertEq(weth.totalSupply(), address(weth).balance);
    }

    function testWithdrawMoreThanBalanceReverts() public {
        vm.prank(alice);
        weth.deposit{value: 1 ether}();

        vm.prank(alice);
        vm.expectRevert();
        weth.withdraw(2 ether);
    }

    function testPlainEthTransferWraps() public {
        vm.prank(alice);
        (bool success,) = address(weth).call{value: 1 ether}("");
        assertTrue(success);
        assertEq(weth.balanceOf(alice), 1 ether);
    }
}
