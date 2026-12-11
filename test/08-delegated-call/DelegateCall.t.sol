// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {DelegateLogic} from "../../src/08-delegated-call/DelegateLogic.sol";
import {DelegateCaller} from "../../src/08-delegated-call/DelegateCaller.sol";

contract DelegateCallTest is Test {
    DelegateLogic internal logic; // contract B (code)
    DelegateCaller internal caller; // contract A (storage)
    address internal user = makeAddr("user");

    function setUp() public {
        logic = new DelegateLogic();
        caller = new DelegateCaller(address(logic));
    }

    function testDelegateCallWritesToCallerStorageNotLogic() public {
        vm.prank(user);
        caller.delegateSetValue(99);

        // A's storage changed...
        assertEq(caller.storedValue(), 99);
        // ...B's storage did not, even though B's code ran.
        assertEq(logic.storedValue(), 0);
    }

    function testDelegateCallPreservesOriginalMsgSender() public {
        vm.prank(user);
        caller.delegateSetValue(1);

        // Delegated code saw the original user as msg.sender, not contract A.
        // (Compare with call() in assignment 07, where B saw A as msg.sender.)
        assertEq(caller.lastSender(), user);
        assertEq(logic.lastSender(), address(0));
    }
}
