// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MultiSigWallet} from "../../src/06-multisig-wallet/MultiSigWallet.sol";

contract MultiSigWalletTest is Test {
    MultiSigWallet internal wallet;
    address internal owner1 = makeAddr("owner1");
    address internal owner2 = makeAddr("owner2");
    address internal owner3 = makeAddr("owner3");
    address internal recipient = makeAddr("recipient");
    address internal stranger = makeAddr("stranger");

    function setUp() public {
        address[] memory owners = new address[](3);
        owners[0] = owner1;
        owners[1] = owner2;
        owners[2] = owner3;
        wallet = new MultiSigWallet(owners, 2); // 2-of-3
        vm.deal(address(wallet), 10 ether);
    }

    function _submitPayment() internal returns (uint256 txId) {
        vm.prank(owner1);
        txId = wallet.submitTransaction(recipient, 1 ether, "");
    }

    function testOneApprovalIsInsufficient() public {
        uint256 txId = _submitPayment();
        vm.prank(owner1);
        wallet.approveTransaction(txId);

        vm.prank(owner1);
        vm.expectRevert(MultiSigWallet.MultiSig__NotEnoughApprovals.selector);
        wallet.executeTransaction(txId);
        assertEq(recipient.balance, 0);
    }

    function testTwoApprovalsExecutePayment() public {
        uint256 txId = _submitPayment();
        vm.prank(owner1);
        wallet.approveTransaction(txId);
        vm.prank(owner2);
        wallet.approveTransaction(txId);

        vm.prank(owner3);
        wallet.executeTransaction(txId);

        assertEq(recipient.balance, 1 ether);
        assertEq(address(wallet).balance, 9 ether);
        (,, bool executed, uint256 approvals) = wallet.getTransaction(txId);
        assertTrue(executed);
        assertEq(approvals, 2);
    }

    function testExecutedPaymentCannotExecuteAgain() public {
        uint256 txId = _submitPayment();
        vm.prank(owner1);
        wallet.approveTransaction(txId);
        vm.prank(owner2);
        wallet.approveTransaction(txId);
        vm.prank(owner1);
        wallet.executeTransaction(txId);

        vm.prank(owner2);
        vm.expectRevert(MultiSigWallet.MultiSig__AlreadyExecuted.selector);
        wallet.executeTransaction(txId);
        assertEq(recipient.balance, 1 ether); // paid exactly once
    }

    function testSameOwnerCannotApproveTwice() public {
        uint256 txId = _submitPayment();
        vm.startPrank(owner1);
        wallet.approveTransaction(txId);
        vm.expectRevert(MultiSigWallet.MultiSig__AlreadyApproved.selector);
        wallet.approveTransaction(txId);
        vm.stopPrank();
    }

    function testNonOwnerCannotSubmitOrApprove() public {
        vm.prank(stranger);
        vm.expectRevert(MultiSigWallet.MultiSig__NotOwner.selector);
        wallet.submitTransaction(recipient, 1 ether, "");

        uint256 txId = _submitPayment();
        vm.prank(stranger);
        vm.expectRevert(MultiSigWallet.MultiSig__NotOwner.selector);
        wallet.approveTransaction(txId);
    }

    function testRevokeApprovalDropsBelowThreshold() public {
        uint256 txId = _submitPayment();
        vm.prank(owner1);
        wallet.approveTransaction(txId);
        vm.prank(owner2);
        wallet.approveTransaction(txId);
        vm.prank(owner2);
        wallet.revokeApproval(txId);

        vm.prank(owner1);
        vm.expectRevert(MultiSigWallet.MultiSig__NotEnoughApprovals.selector);
        wallet.executeTransaction(txId);
    }
}
