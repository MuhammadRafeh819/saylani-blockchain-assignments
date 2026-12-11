// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {SimpleStorage} from "../../src/01-foundry-setup/SimpleStorage.sol";

contract SimpleStorageTest is Test {
    SimpleStorage internal simpleStorage;
    address internal stranger = makeAddr("stranger");

    event ValueChanged(uint256 oldValue, uint256 newValue, address indexed changedBy);

    function setUp() public {
        simpleStorage = new SimpleStorage(7);
    }

    function testInitialValue() public view {
        assertEq(simpleStorage.retrieve(), 7);
        assertEq(simpleStorage.owner(), address(this));
    }

    function testOwnerCanStoreAndEventIsEmitted() public {
        vm.expectEmit(true, false, false, true);
        emit ValueChanged(7, 42, address(this));
        simpleStorage.store(42);
        assertEq(simpleStorage.retrieve(), 42);
    }

    function testNonOwnerStoreReverts() public {
        vm.prank(stranger);
        vm.expectRevert(SimpleStorage.SimpleStorage__NotOwner.selector);
        simpleStorage.store(100);
        assertEq(simpleStorage.retrieve(), 7);
    }
}
