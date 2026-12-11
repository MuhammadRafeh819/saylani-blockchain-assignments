// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {CounterV1} from "../../src/13-uups-proxy/CounterV1.sol";
import {CounterV2} from "../../src/13-uups-proxy/CounterV2.sol";

contract UUPSProxyTest is Test {
    address internal owner = makeAddr("owner");
    address internal stranger = makeAddr("stranger");
    address internal proxyAddress;
    CounterV1 internal counter; // V1 interface at the proxy address

    function setUp() public {
        CounterV1 implementation = new CounterV1();
        bytes memory initData = abi.encodeCall(CounterV1.initialize, (owner, 7));
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        proxyAddress = address(proxy);
        counter = CounterV1(proxyAddress);
    }

    function testValueSetThroughProxy() public {
        assertEq(counter.value(), 7);
        assertEq(counter.version(), 1);
        counter.setValue(42);
        assertEq(counter.value(), 42);
    }

    function testUpgradePreservesValueAndAddsFunction() public {
        counter.setValue(42);

        CounterV2 implementationV2 = new CounterV2();
        vm.prank(owner);
        counter.upgradeToAndCall(address(implementationV2), "");

        // Same proxy address, old value preserved, new V2 functions available.
        CounterV2 counterV2 = CounterV2(proxyAddress);
        assertEq(counterV2.value(), 42);
        assertEq(counterV2.version(), 2);
        counterV2.increment();
        assertEq(counterV2.value(), 43);
        counterV2.decrement();
        assertEq(counterV2.value(), 42);
    }

    function testNonOwnerCannotUpgrade() public {
        CounterV2 implementationV2 = new CounterV2();
        vm.prank(stranger);
        vm.expectRevert();
        counter.upgradeToAndCall(address(implementationV2), "");
    }

    function testImplementationCannotBeInitializedDirectly() public {
        CounterV1 implementation = new CounterV1();
        vm.expectRevert();
        implementation.initialize(owner, 1);
    }

    function testProxyCannotBeInitializedTwice() public {
        vm.expectRevert();
        counter.initialize(owner, 1);
    }
}
