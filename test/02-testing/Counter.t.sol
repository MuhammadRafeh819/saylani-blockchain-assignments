// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Counter} from "../../src/02-testing/Counter.sol";

/// @notice Demonstrates: setUp fixture, happy-path tests, vm.expectRevert,
///         event checks and a fuzz test.
contract CounterTest is Test {
    Counter internal counter;

    event CountChanged(uint256 newCount);

    function setUp() public {
        counter = new Counter();
    }

    function testStartsAtZero() public view {
        assertEq(counter.count(), 0);
    }

    function testIncrement() public {
        vm.expectEmit(false, false, false, true);
        emit CountChanged(1);
        counter.increment();
        assertEq(counter.count(), 1);
    }

    function testDecrementAfterIncrement() public {
        counter.increment();
        counter.increment();
        counter.decrement();
        assertEq(counter.count(), 1);
    }

    function testDecrementAtZeroReverts() public {
        vm.expectRevert(Counter.Counter__Underflow.selector);
        counter.decrement();
    }

    function testFuzzSetCount(uint256 value) public {
        counter.setCount(value);
        assertEq(counter.count(), value);
    }

    function testFuzzIncrementFromAnyValue(uint256 value) public {
        vm.assume(value < type(uint256).max);
        counter.setCount(value);
        counter.increment();
        assertEq(counter.count(), value + 1);
    }
}
