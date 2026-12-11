// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

/// @title EIP712PaymentVerifier
/// @notice Assignment 10: verify a typed structured payment message
///         (EIP-712). The domain separator binds the signature to this
///         chain and this contract, so it cannot be replayed elsewhere.
contract EIP712PaymentVerifier is EIP712 {
    struct Payment {
        address recipient;
        uint256 amount;
    }

    bytes32 public constant PAYMENT_TYPEHASH = keccak256("Payment(address recipient,uint256 amount)");

    constructor() EIP712("EIP712Payment", "1") {}

    /// @notice The EIP-712 digest a wallet signs for this payment.
    function hashPayment(address recipient, uint256 amount) public view returns (bytes32) {
        bytes32 structHash = keccak256(abi.encode(PAYMENT_TYPEHASH, recipient, amount));
        return _hashTypedDataV4(structHash);
    }

    function verify(address expectedSigner, address recipient, uint256 amount, bytes memory signature)
        external
        view
        returns (bool)
    {
        return ECDSA.recover(hashPayment(recipient, amount), signature) == expectedSigner;
    }
}
