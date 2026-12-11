// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {EIP191Verifier} from "../../src/09-eip191/EIP191Verifier.sol";

contract EIP191VerifierTest is Test {
    EIP191Verifier internal verifier;
    uint256 internal signerKey = 0xA11CE;
    address internal signer;

    function setUp() public {
        verifier = new EIP191Verifier();
        signer = vm.addr(signerKey);
    }

    function _sign(string memory message) internal view returns (bytes memory) {
        bytes32 hash = verifier.getMessageHash(message);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, hash);
        return abi.encodePacked(r, s, v);
    }

    function testValidSignatureRecoversSigner() public view {
        bytes memory signature = _sign("I approve this payment");
        assertEq(verifier.recoverSigner("I approve this payment", signature), signer);
        assertTrue(verifier.verify(signer, "I approve this payment", signature));
    }

    function testChangingOneWordBreaksVerification() public view {
        bytes memory signature = _sign("I approve this payment");
        // Same signature, one word changed: recovered address no longer matches.
        assertFalse(verifier.verify(signer, "I reject this payment", signature));
        assertTrue(verifier.recoverSigner("I reject this payment", signature) != signer);
    }
}
