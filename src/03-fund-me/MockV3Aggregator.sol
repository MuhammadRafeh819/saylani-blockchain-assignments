// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AggregatorV3Interface} from "./AggregatorV3Interface.sol";

/// @notice Test double for a Chainlink price feed. Lets tests set the ETH price
///         without a fork or a live network.
contract MockV3Aggregator is AggregatorV3Interface {
    uint8 public immutable decimals;
    int256 private s_answer;

    constructor(uint8 decimals_, int256 initialAnswer) {
        decimals = decimals_;
        s_answer = initialAnswer;
    }

    function updateAnswer(int256 newAnswer) external {
        s_answer = newAnswer;
    }

    function latestRoundData() external view returns (uint80, int256, uint256, uint256, uint80) {
        return (1, s_answer, block.timestamp, block.timestamp, 1);
    }
}
