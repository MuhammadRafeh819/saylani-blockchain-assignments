// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";

/// @title EIP191Verifier
/// @notice Assignment 09: verify a plain-text message signed in a wallet
///         (EIP-191 "personal sign") by recovering the signer's address.
/// @dev EIP-191 prefixes the message with
///      "\x19Ethereum Signed Message:\n" + length before hashing, so a
///      signed message can never be confused with a signed transaction.
contract EIP191Verifier {
    /// @notice The exact hash a wallet signs for `message`.
    function getMessageHash(string memory message) public pure returns (bytes32) {
        return MessageHashUtils.toEthSignedMessageHash(bytes(message));
    }

    /// @notice Recover the signer address from a signature over `message`.
    function recoverSigner(string memory message, bytes memory signature) public pure returns (address) {
        return ECDSA.recover(getMessageHash(message), signature);
    }

    /// @notice True only if `signature` over `message` came from `expectedSigner`.
    function verify(address expectedSigner, string memory message, bytes memory signature)
        external
        pure
        returns (bool)
    {
        return recoverSigner(message, signature) == expectedSigner;
    }
}
