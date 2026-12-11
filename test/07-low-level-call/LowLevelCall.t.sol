// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {CallTarget} from "../../src/07-low-level-call/CallTarget.sol";
import {LowLevelCaller} from "../../src/07-low-level-call/LowLevelCaller.sol";

contract LowLevelCallTest is Test {
    CallTarget internal target; // contract B
    LowLevelCaller internal caller; // contract A

    function setUp() public {
        target = new CallTarget();
        caller = new LowLevelCaller();
    }

    function testCallSucceedsAndUpdatesTargetStorage() public {
        (bool success, uint256 returned) = caller.callSetValue(address(target), 21);

        assertTrue(success);
        assertEq(returned, 42); // B returns newValue * 2, decoded by A
        // The update happened in B's storage, and B saw A as msg.sender.
        assertEq(target.storedValue(), 21);
        assertEq(target.lastCaller(), address(caller));
    }

    function testCallToRevertingFunctionReturnsFalse() public {
        bool success = caller.callFailingFunction(address(target));
        assertFalse(success); // A did not revert; failure is in the flag
    }
}
