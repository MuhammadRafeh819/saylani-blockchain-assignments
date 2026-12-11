// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {EIP712} from "@openzeppelin/contracts/utils/cryptography/EIP712.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

/// @title TransferWithAuthorizationToken
/// @notice Assignment 11: EIP-3009 transferWithAuthorization. The token
///         holder signs an authorization (recipient, amount, validity
///         window, unique nonce); anyone else (a relayer) can submit it
///         and pay the gas. Each nonce works exactly once.
contract TransferWithAuthorizationToken is ERC20, EIP712 {
    error EIP3009__AuthorizationExpired();
    error EIP3009__AuthorizationNotYetValid();
    error EIP3009__AuthorizationAlreadyUsed();
    error EIP3009__InvalidSignature();

    event AuthorizationUsed(address indexed authorizer, bytes32 indexed nonce);

    bytes32 public constant TRANSFER_WITH_AUTHORIZATION_TYPEHASH = keccak256(
        "TransferWithAuthorization(address from,address to,uint256 value,uint256 validAfter,uint256 validBefore,bytes32 nonce)"
    );

    mapping(address => mapping(bytes32 => bool)) public authorizationState;

    constructor(uint256 initialSupply) ERC20("AuthorizationToken", "AUTH") EIP712("AuthorizationToken", "1") {
        _mint(msg.sender, initialSupply);
    }

    /// @notice The EIP-712 digest the holder signs.
    function authorizationDigest(
        address from,
        address to,
        uint256 value,
        uint256 validAfter,
        uint256 validBefore,
        bytes32 nonce
    ) public view returns (bytes32) {
        bytes32 structHash = keccak256(
            abi.encode(TRANSFER_WITH_AUTHORIZATION_TYPEHASH, from, to, value, validAfter, validBefore, nonce)
        );
        return _hashTypedDataV4(structHash);
    }

    function transferWithAuthorization(
        address from,
        address to,
        uint256 value,
        uint256 validAfter,
        uint256 validBefore,
        bytes32 nonce,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        if (block.timestamp <= validAfter) revert EIP3009__AuthorizationNotYetValid();
        if (block.timestamp >= validBefore) revert EIP3009__AuthorizationExpired();
        if (authorizationState[from][nonce]) revert EIP3009__AuthorizationAlreadyUsed();

        bytes32 digest = authorizationDigest(from, to, value, validAfter, validBefore, nonce);
        if (ECDSA.recover(digest, v, r, s) != from) revert EIP3009__InvalidSignature();

        // Mark used BEFORE moving tokens: the authorization can never replay.
        authorizationState[from][nonce] = true;
        emit AuthorizationUsed(from, nonce);
        _transfer(from, to, value);
    }
}
