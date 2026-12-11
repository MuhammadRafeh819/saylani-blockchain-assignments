// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Client, IAny2EVMMessageReceiver} from "./CCIPInterfaces.sol";
import {IERC165} from "@openzeppelin/contracts/utils/introspection/IERC165.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title CCIPTokenReceiver
/// @notice Assignment 16 (destination chain): receives CCIP messages.
/// @dev On a real destination chain, Chainlink's Router delivers the tokens
///      to this contract and then calls ccipReceive. Only the router may
///      call it. The beneficiary address travels in the message data; the
///      received tokens are forwarded to that beneficiary.
contract CCIPTokenReceiver is IAny2EVMMessageReceiver, IERC165 {
    error Receiver__OnlyRouter();

    event TokensReceived(
        bytes32 indexed messageId, uint64 indexed sourceChainSelector, address beneficiary, uint256 amount
    );

    address public immutable router;
    bytes32 public lastMessageId;
    address public lastBeneficiary;
    uint256 public lastAmount;

    constructor(address routerAddress) {
        router = routerAddress;
    }

    /// @notice CCIP checks this via ERC-165: if it returned false, CCIP would
    ///         only transfer tokens to this contract and never call ccipReceive.
    function supportsInterface(bytes4 interfaceId) public pure override returns (bool) {
        return interfaceId == type(IAny2EVMMessageReceiver).interfaceId || interfaceId == type(IERC165).interfaceId;
    }

    function ccipReceive(Client.Any2EVMMessage calldata message) external override {
        if (msg.sender != router) revert Receiver__OnlyRouter();

        address beneficiary = abi.decode(message.data, (address));
        uint256 amount = 0;
        for (uint256 i = 0; i < message.destTokenAmounts.length; i++) {
            Client.EVMTokenAmount memory tokenAmount = message.destTokenAmounts[i];
            amount += tokenAmount.amount;
            IERC20(tokenAmount.token).transfer(beneficiary, tokenAmount.amount);
        }

        lastMessageId = message.messageId;
        lastBeneficiary = beneficiary;
        lastAmount = amount;
        emit TokensReceived(message.messageId, message.sourceChainSelector, beneficiary, amount);
    }
}
