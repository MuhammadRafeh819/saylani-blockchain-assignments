// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {AggregatorV3Interface} from "./AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConverter.sol";

/// @title FundMe
/// @notice Assignment 03: accepts ETH contributions worth at least $5,
///         records how much each address contributed, and lets only the
///         owner withdraw the full balance.
contract FundMe {
    using PriceConverter for uint256;

    error FundMe__NotOwner();
    error FundMe__BelowMinimumUsd();
    error FundMe__WithdrawFailed();

    event Funded(address indexed funder, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);

    uint256 public constant MINIMUM_USD = 5e18; // $5 with 18 decimals

    address public immutable owner;
    AggregatorV3Interface public immutable priceFeed;

    mapping(address => uint256) private s_amountFunded;
    address[] private s_funders;

    constructor(address priceFeedAddress) {
        owner = msg.sender;
        priceFeed = AggregatorV3Interface(priceFeedAddress);
    }

    modifier onlyOwner() {
        if (msg.sender != owner) revert FundMe__NotOwner();
        _;
    }

    function fund() public payable {
        if (msg.value.convertEthToUsd(priceFeed) < MINIMUM_USD) {
            revert FundMe__BelowMinimumUsd();
        }
        if (s_amountFunded[msg.sender] == 0) {
            s_funders.push(msg.sender);
        }
        s_amountFunded[msg.sender] += msg.value;
        emit Funded(msg.sender, msg.value);
    }

    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        for (uint256 i = 0; i < s_funders.length; i++) {
            s_amountFunded[s_funders[i]] = 0;
        }
        delete s_funders;

        (bool success,) = payable(owner).call{value: balance}("");
        if (!success) revert FundMe__WithdrawFailed();
        emit Withdrawn(owner, balance);
    }

    function getAmountFunded(address funder) external view returns (uint256) {
        return s_amountFunded[funder];
    }

    function getFunder(uint256 index) external view returns (address) {
        return s_funders[index];
    }

    function getFundersCount() external view returns (uint256) {
        return s_funders.length;
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }
}
