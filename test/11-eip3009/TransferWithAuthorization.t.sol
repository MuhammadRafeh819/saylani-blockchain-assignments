// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {TransferWithAuthorizationToken} from "../../src/11-eip3009/TransferWithAuthorizationToken.sol";

contract TransferWithAuthorizationTest is Test {
    TransferWithAuthorizationToken internal token;
    uint256 internal holderKey = 0xCAFE;
    address internal holder;
    address internal recipient = makeAddr("recipient");
    address internal relayer = makeAddr("relayer");

    bytes32 internal nonce = keccak256("unique-nonce-1");
    uint256 internal validAfter;
    uint256 internal validBefore;

    function setUp() public {
        token = new TransferWithAuthorizationToken(1_000_000 ether);
        holder = vm.addr(holderKey);
        token.transfer(holder, 1000 ether);
        validAfter = block.timestamp;
        validBefore = block.timestamp + 1 hours;
        vm.warp(block.timestamp + 1); // inside the validity window
    }

    function _sign(uint256 value, bytes32 nonce_) internal view returns (uint8 v, bytes32 r, bytes32 s) {
        bytes32 digest = token.authorizationDigest(holder, recipient, value, validAfter, validBefore, nonce_);
        return vm.sign(holderKey, digest);
    }

    function testRelayerSubmitsHoldersAuthorization() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(100 ether, nonce);

        // The holder never sends a transaction; the relayer submits and pays gas.
        vm.prank(relayer);
        token.transferWithAuthorization(holder, recipient, 100 ether, validAfter, validBefore, nonce, v, r, s);

        assertEq(token.balanceOf(recipient), 100 ether);
        assertEq(token.balanceOf(holder), 900 ether);
        assertTrue(token.authorizationState(holder, nonce));
    }

    function testAuthorizationWorksOnlyOnce() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(100 ether, nonce);
        vm.prank(relayer);
        token.transferWithAuthorization(holder, recipient, 100 ether, validAfter, validBefore, nonce, v, r, s);

        vm.prank(relayer);
        vm.expectRevert(TransferWithAuthorizationToken.EIP3009__AuthorizationAlreadyUsed.selector);
        token.transferWithAuthorization(holder, recipient, 100 ether, validAfter, validBefore, nonce, v, r, s);
    }

    function testExpiredAuthorizationReverts() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(100 ether, nonce);
        vm.warp(validBefore + 1);
        vm.prank(relayer);
        vm.expectRevert(TransferWithAuthorizationToken.EIP3009__AuthorizationExpired.selector);
        token.transferWithAuthorization(holder, recipient, 100 ether, validAfter, validBefore, nonce, v, r, s);
    }

    function testWrongSignerReverts() public {
        // Signed by a different key than the holder.
        bytes32 digest = token.authorizationDigest(holder, recipient, 100 ether, validAfter, validBefore, nonce);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(0xBAD, digest);
        vm.prank(relayer);
        vm.expectRevert(TransferWithAuthorizationToken.EIP3009__InvalidSignature.selector);
        token.transferWithAuthorization(holder, recipient, 100 ether, validAfter, validBefore, nonce, v, r, s);
    }
}
