// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Client, IRouterClient} from "./CCIPInterfaces.sol";
import {CCIPTokenReceiver} from "./CCIPTokenReceiver.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @notice Local test double for the Chainlink CCIP Router. It charges a
///         fixed native fee, pulls the tokens, returns a messageId, and can
///         simulate destination delivery in the same EVM. It does NOT move
///         anything cross-chain; real evidence needs two testnets.
contract MockCCIPRouter is IRouterClient {
    uint256 public constant FEE = 0.01 ether;
    uint256 private s_nonce;

    function getFee(uint64, Client.EVM2AnyMessage memory) external pure returns (uint256) {
        return FEE;
    }

    function ccipSend(uint64 destinationChainSelector, Client.EVM2AnyMessage calldata message)
        external
        payable
        returns (bytes32 messageId)
    {
        require(msg.value >= FEE, "MockRouter: fee too low");
        for (uint256 i = 0; i < message.tokenAmounts.length; i++) {
            IERC20(message.tokenAmounts[i].token)
                .transferFrom(msg.sender, address(this), message.tokenAmounts[i].amount);
        }
        messageId = keccak256(abi.encode(block.chainid, destinationChainSelector, msg.sender, s_nonce++));
    }

    /// @notice Simulate CCIP delivery on the destination chain: hand the
    ///         tokens to the receiver contract, then call ccipReceive as
    ///         the router would.
    function deliver(
        address receiverContract,
        bytes32 messageId,
        uint64 sourceChainSelector,
        address originalSender,
        bytes calldata data,
        address token,
        uint256 amount
    ) external {
        IERC20(token).transfer(receiverContract, amount);
        Client.EVMTokenAmount[] memory destTokenAmounts = new Client.EVMTokenAmount[](1);
        destTokenAmounts[0] = Client.EVMTokenAmount({token: token, amount: amount});
        Client.Any2EVMMessage memory message = Client.Any2EVMMessage({
            messageId: messageId,
            sourceChainSelector: sourceChainSelector,
            sender: abi.encode(originalSender),
            data: data,
            destTokenAmounts: destTokenAmounts
        });
        CCIPTokenReceiver(receiverContract).ccipReceive(message);
    }
}
