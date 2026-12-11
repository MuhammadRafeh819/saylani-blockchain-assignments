// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Client, IRouterClient, ExtraArgs} from "./CCIPInterfaces.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title CCIPTokenSender
/// @notice Assignment 16 (source chain): send tokens to another chain via
///         Chainlink CCIP, paying the CCIP fee in the native gas token.
/// @dev Flow: user approves this contract for `amount` tokens and sends
///      enough native token to cover the router fee. The router pulls the
///      tokens (this contract approves the router) and returns a messageId
///      that can be traced on the CCIP explorer.
contract CCIPTokenSender is Ownable {
    error Sender__InsufficientFee(uint256 required, uint256 provided);
    error Sender__TransferFailed();
    error Sender__RefundFailed();

    event TokensSent(
        bytes32 indexed messageId,
        uint64 indexed destinationChainSelector,
        address receiver,
        address beneficiary,
        address token,
        uint256 amount,
        uint256 fee
    );

    IRouterClient public immutable router;

    constructor(address routerAddress) Ownable(msg.sender) {
        router = IRouterClient(routerAddress);
    }

    function sendTokens(
        uint64 destinationChainSelector,
        address receiver,
        address beneficiary,
        address token,
        uint256 amount
    ) external payable returns (bytes32 messageId) {
        Client.EVMTokenAmount[] memory tokenAmounts = new Client.EVMTokenAmount[](1);
        tokenAmounts[0] = Client.EVMTokenAmount({token: token, amount: amount});

        Client.EVM2AnyMessage memory message = Client.EVM2AnyMessage({
            receiver: abi.encode(receiver),
            data: abi.encode(beneficiary),
            tokenAmounts: tokenAmounts,
            feeToken: address(0), // native fee
            // 200k gas for ccipReceive on destination; out-of-order allowed.
            extraArgs: ExtraArgs.encode(200_000, true)
        });

        uint256 fee = router.getFee(destinationChainSelector, message);
        if (msg.value < fee) revert Sender__InsufficientFee(fee, msg.value);

        if (!IERC20(token).transferFrom(msg.sender, address(this), amount)) {
            revert Sender__TransferFailed();
        }
        IERC20(token).approve(address(router), amount);

        messageId = router.ccipSend{value: fee}(destinationChainSelector, message);

        // Refund any excess native token sent for fees.
        uint256 excess = msg.value - fee;
        if (excess > 0) {
            (bool refunded,) = payable(msg.sender).call{value: excess}("");
            if (!refunded) revert Sender__RefundFailed();
        }

        emit TokensSent(messageId, destinationChainSelector, receiver, beneficiary, token, amount, fee);
    }
}
