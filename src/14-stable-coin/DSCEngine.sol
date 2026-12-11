// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {DecentralizedStableCoin} from "./DecentralizedStableCoin.sol";
import {AggregatorV3Interface} from "../03-fund-me/AggregatorV3Interface.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title DSCEngine
/// @notice Assignment 14 (Patrick Collins style): deposit collateral, value
///         it with a price feed, mint DSC against it.
/// @dev Rules:
///      - Liquidation threshold 50%: you may mint up to 50% of your
///        collateral value (200% over-collateralized).
///      - Health factor = (collateralValue * 50%) / debt. Below 1e18 the
///        position can be liquidated.
///      - Liquidators repay part of the debt and receive the equivalent
///        collateral plus a 10% bonus.
contract DSCEngine {
    error DSCEngine__ZeroAmount();
    error DSCEngine__TransferFailed();
    error DSCEngine__BreaksHealthFactor(uint256 healthFactor);
    error DSCEngine__HealthFactorOk();
    error DSCEngine__HealthFactorNotImproved();

    event CollateralDeposited(address indexed user, uint256 amount);
    event CollateralRedeemed(address indexed from, address indexed to, uint256 amount);
    event DscMinted(address indexed user, uint256 amount);
    event DscBurned(address indexed user, uint256 amount);

    uint256 private constant ADDITIONAL_FEED_PRECISION = 1e10; // feed 8 decimals -> 18
    uint256 private constant PRECISION = 1e18;
    uint256 private constant LIQUIDATION_THRESHOLD = 50; // percent
    uint256 private constant LIQUIDATION_PRECISION = 100;
    uint256 private constant LIQUIDATION_BONUS = 10; // percent
    uint256 private constant MIN_HEALTH_FACTOR = 1e18;

    DecentralizedStableCoin public immutable dsc;
    IERC20 public immutable collateralToken;
    AggregatorV3Interface public immutable priceFeed;

    mapping(address => uint256) private s_collateralDeposited;
    mapping(address => uint256) private s_dscMinted; // debt

    constructor(address dscAddress, address collateralAddress, address priceFeedAddress) {
        dsc = DecentralizedStableCoin(dscAddress);
        collateralToken = IERC20(collateralAddress);
        priceFeed = AggregatorV3Interface(priceFeedAddress);
    }

    // ---------------- external ----------------

    function depositCollateral(uint256 amount) external {
        if (amount == 0) revert DSCEngine__ZeroAmount();
        s_collateralDeposited[msg.sender] += amount;
        emit CollateralDeposited(msg.sender, amount);
        if (!collateralToken.transferFrom(msg.sender, address(this), amount)) {
            revert DSCEngine__TransferFailed();
        }
    }

    function mintDsc(uint256 amount) external {
        if (amount == 0) revert DSCEngine__ZeroAmount();
        s_dscMinted[msg.sender] += amount;
        _revertIfHealthFactorBroken(msg.sender);
        emit DscMinted(msg.sender, amount);
        dsc.mint(msg.sender, amount);
    }

    function burnDsc(uint256 amount) external {
        if (amount == 0) revert DSCEngine__ZeroAmount();
        _burnDsc(amount, msg.sender, msg.sender);
    }

    function redeemCollateral(uint256 amount) external {
        if (amount == 0) revert DSCEngine__ZeroAmount();
        _redeemCollateral(amount, msg.sender, msg.sender);
        _revertIfHealthFactorBroken(msg.sender);
    }

    /// @notice Liquidate an unhealthy position: repay `debtToCover` of the
    ///         user's DSC debt, receive collateral worth that much + 10%.
    function liquidate(address user, uint256 debtToCover) external {
        if (debtToCover == 0) revert DSCEngine__ZeroAmount();
        uint256 startingHealthFactor = _healthFactor(user);
        if (startingHealthFactor >= MIN_HEALTH_FACTOR) revert DSCEngine__HealthFactorOk();

        uint256 collateralForDebt = getTokenAmountFromUsd(debtToCover);
        uint256 bonus = (collateralForDebt * LIQUIDATION_BONUS) / LIQUIDATION_PRECISION;
        uint256 totalCollateralToSeize = collateralForDebt + bonus;

        _redeemCollateral(totalCollateralToSeize, user, msg.sender);
        _burnDsc(debtToCover, user, msg.sender);

        uint256 endingHealthFactor = _healthFactor(user);
        if (endingHealthFactor <= startingHealthFactor) revert DSCEngine__HealthFactorNotImproved();
    }

    // ---------------- views ----------------

    function getUsdValue(uint256 tokenAmount) public view returns (uint256) {
        (, int256 price,,,) = priceFeed.latestRoundData();
        require(price > 0, "DSCEngine: invalid price");
        return (uint256(price) * ADDITIONAL_FEED_PRECISION * tokenAmount) / PRECISION;
    }

    function getTokenAmountFromUsd(uint256 usdAmount) public view returns (uint256) {
        (, int256 price,,,) = priceFeed.latestRoundData();
        require(price > 0, "DSCEngine: invalid price");
        return (usdAmount * PRECISION) / (uint256(price) * ADDITIONAL_FEED_PRECISION);
    }

    function getAccountInformation(address user)
        public
        view
        returns (uint256 totalDscMinted, uint256 collateralValueInUsd)
    {
        totalDscMinted = s_dscMinted[user];
        collateralValueInUsd = getUsdValue(s_collateralDeposited[user]);
    }

    function getHealthFactor(address user) external view returns (uint256) {
        return _healthFactor(user);
    }

    function getCollateralBalance(address user) external view returns (uint256) {
        return s_collateralDeposited[user];
    }

    function getDebt(address user) external view returns (uint256) {
        return s_dscMinted[user];
    }

    // ---------------- internal ----------------

    function _healthFactor(address user) internal view returns (uint256) {
        (uint256 totalDscMinted, uint256 collateralValueInUsd) = getAccountInformation(user);
        if (totalDscMinted == 0) return type(uint256).max;
        uint256 collateralAdjusted = (collateralValueInUsd * LIQUIDATION_THRESHOLD) / LIQUIDATION_PRECISION;
        return (collateralAdjusted * PRECISION) / totalDscMinted;
    }

    function _revertIfHealthFactorBroken(address user) internal view {
        uint256 healthFactor = _healthFactor(user);
        if (healthFactor < MIN_HEALTH_FACTOR) revert DSCEngine__BreaksHealthFactor(healthFactor);
    }

    function _redeemCollateral(uint256 amount, address from, address to) internal {
        s_collateralDeposited[from] -= amount;
        emit CollateralRedeemed(from, to, amount);
        if (!collateralToken.transfer(to, amount)) revert DSCEngine__TransferFailed();
    }

    function _burnDsc(uint256 amount, address onBehalfOf, address dscFrom) internal {
        s_dscMinted[onBehalfOf] -= amount;
        emit DscBurned(onBehalfOf, amount);
        if (!dsc.transferFrom(dscFrom, address(this), amount)) revert DSCEngine__TransferFailed();
        dsc.burn(amount);
    }
}
