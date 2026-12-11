// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {EIP712PaymentVerifier} from "../../src/10-eip712/EIP712PaymentVerifier.sol";

contract EIP712PaymentVerifierTest is Test {
    EIP712PaymentVerifier internal verifier;
    uint256 internal signerKey = 0xB0B;
    address internal signer;
    address internal recipient = makeAddr("recipient");
    address internal other = makeAddr("other");

    function setUp() public {
        verifier = new EIP712PaymentVerifier();
        signer = vm.addr(signerKey);
    }

    function _sign(address to, uint256 amount) internal view returns (bytes memory) {
        bytes32 digest = verifier.hashPayment(to, amount);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(signerKey, digest);
        return abi.encodePacked(r, s, v);
    }

    function testValidTypedDataSignatureVerifies() public view {
        bytes memory signature = _sign(recipient, 100 ether);
        assertTrue(verifier.verify(signer, recipient, 100 ether, signature));
    }

    function testChangedAmountFails() public view {
        bytes memory signature = _sign(recipient, 100 ether);
        assertFalse(verifier.verify(signer, recipient, 200 ether, signature));
    }

    function testChangedRecipientFails() public view {
        bytes memory signature = _sign(recipient, 100 ether);
        assertFalse(verifier.verify(signer, other, 100 ether, signature));
    }

    function testSignatureDoesNotVerifyOnAnotherContract() public {
        bytes memory signature = _sign(recipient, 100 ether);
        // Same code, different verifying contract => different domain separator.
        EIP712PaymentVerifier other = new EIP712PaymentVerifier();
        assertFalse(other.verify(signer, recipient, 100 ether, signature));
    }
}
