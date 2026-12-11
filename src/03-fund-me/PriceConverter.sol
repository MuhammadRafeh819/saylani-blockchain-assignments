// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AggregatorV3Interface} from "./AggregatorV3Interface.sol";

/// @notice Converts an ETH amount to its USD value using a price feed.
/// @dev Feed answers use 8 decimals (e.g. $2,000 = 2000e8). We scale the price
///      to 18 decimals so it matches wei-denominated ETH amounts.
library PriceConverter {
    function getEthPriceInUsd(AggregatorV3Interface priceFeed) internal view returns (uint256) {
        (, int256 answer,,,) = priceFeed.latestRoundData();
        require(answer > 0, "PriceConverter: invalid price");
        return uint256(answer) * 1e10; // 8 decimals -> 18 decimals
    }

    function convertEthToUsd(uint256 ethAmount, AggregatorV3Interface priceFeed) internal view returns (uint256) {
        uint256 ethPrice = getEthPriceInUsd(priceFeed);
        return (ethPrice * ethAmount) / 1e18;
    }
}
