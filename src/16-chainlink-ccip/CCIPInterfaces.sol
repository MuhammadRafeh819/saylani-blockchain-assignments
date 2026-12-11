// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @notice Minimal Chainlink CCIP interfaces, matching the real CCIP
///         Router/Client shapes (docs.chain.link/ccip). On a testnet the
///         sender/receiver below talk to Chainlink's deployed Router;
///         locally MockCCIPRouter implements the same interface for tests.
library Client {
    struct EVMTokenAmount {
        address token;
        uint256 amount;
    }

    struct EVM2AnyMessage {
        bytes receiver; // abi.encode(receiver address on destination)
        bytes data; // arbitrary payload, here abi.encode(beneficiary)
        EVMTokenAmount[] tokenAmounts;
        address feeToken; // address(0) = pay fees in native gas token
        bytes extraArgs;
    }

    struct Any2EVMMessage {
        bytes32 messageId;
        uint64 sourceChainSelector;
        bytes sender; // abi.encode(sender address on source)
        bytes data;
        EVMTokenAmount[] destTokenAmounts;
    }
}

/// @notice Extra-args encoding helpers (CCIP GenericExtraArgsV2).
library ExtraArgs {
    bytes4 internal constant GENERIC_EXTRA_ARGS_V2_TAG = 0x181dcf10;

    struct GenericExtraArgsV2 {
        uint256 gasLimit;
        bool allowOutOfOrderExecution;
    }

    function encode(uint256 gasLimit, bool allowOutOfOrderExecution) internal pure returns (bytes memory) {
        return abi.encodeWithSelector(
            GENERIC_EXTRA_ARGS_V2_TAG,
            GenericExtraArgsV2({gasLimit: gasLimit, allowOutOfOrderExecution: allowOutOfOrderExecution})
        );
    }
}

interface IRouterClient {
    function getFee(uint64 destinationChainSelector, Client.EVM2AnyMessage memory message)
        external
        view
        returns (uint256 fee);

    function ccipSend(uint64 destinationChainSelector, Client.EVM2AnyMessage calldata message)
        external
        payable
        returns (bytes32 messageId);
}

/// @notice Receiver interface CCIP checks via ERC-165 before calling
///         ccipReceive on the destination contract.
interface IAny2EVMMessageReceiver {
    function ccipReceive(Client.Any2EVMMessage calldata message) external;
}
