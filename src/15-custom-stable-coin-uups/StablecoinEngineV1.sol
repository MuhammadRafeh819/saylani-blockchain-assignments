// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {DecentralizedStableCoin} from "../14-stable-coin/DecentralizedStableCoin.sol";
import {AggregatorV3Interface} from "../03-fund-me/AggregatorV3Interface.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/// @title StablecoinEngineV1
/// @notice Assignment 15, V1: collateral-backed stablecoin engine behind a
///         UUPS proxy, with FEE-FREE minting. V2 (next file) upgrades this
///         same proxy to charge a flat $1 mint fee to the treasury.
/// @dev Same health-factor rules as assignment 14: 50% liquidation
///      threshold, health factor must stay >= 1.
contract StablecoinEngineV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    error Engine__ZeroAmount();
    error Engine__TransferFailed();
    error Engine__BreaksHealthFactor(uint256 healthFactor);

    event CollateralDeposited(address indexed user, uint256 amount);
    event DscMinted(address indexed user, uint256 amount, uint256 fee);

    uint256 internal constant ADDITIONAL_FEED_PRECISION = 1e10;
    uint256 internal constant PRECISION = 1e18;
    uint256 internal constant LIQUIDATION_THRESHOLD = 50;
    uint256 internal constant LIQUIDATION_PRECISION = 100;
    uint256 internal constant MIN_HEALTH_FACTOR = 1e18;

    DecentralizedStableCoin public dsc;
    IERC20 public collateralToken;
    AggregatorV3Interface public priceFeed;

    mapping(address => uint256) internal s_collateralDeposited;
    mapping(address => uint256) internal s_dscMinted; // debt

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address owner_, address dscAddress, address collateralAddress, address priceFeedAddress)
        external
        initializer
    {
        __Ownable_init(owner_);
        __UUPSUpgradeable_init();
        dsc = DecentralizedStableCoin(dscAddress);
        collateralToken = IERC20(collateralAddress);
        priceFeed = AggregatorV3Interface(priceFeedAddress);
    }

    function depositCollateral(uint256 amount) external {
        if (amount == 0) revert Engine__ZeroAmount();
        s_collateralDeposited[msg.sender] += amount;
        emit CollateralDeposited(msg.sender, amount);
        if (!collateralToken.transferFrom(msg.sender, address(this), amount)) {
            revert Engine__TransferFailed();
        }
    }

    /// @notice V1 mint: no fee. The full amount goes to the minter.
    function mintDsc(uint256 amount) external virtual {
        _mintDsc(amount, 0, address(0));
    }

    /// @dev Debt increases by the full `amount`. If a fee applies, `fee` DSC
    ///      of the minted amount goes to the treasury and the rest to the
    ///      minter, so the $1 fee is paid in stablecoin.
    function _mintDsc(uint256 amount, uint256 fee, address treasury) internal {
        if (amount == 0) revert Engine__ZeroAmount();
        s_dscMinted[msg.sender] += amount;
        _revertIfHealthFactorBroken(msg.sender);
        emit DscMinted(msg.sender, amount, fee);
        if (fee > 0) dsc.mint(treasury, fee);
        dsc.mint(msg.sender, amount - fee);
    }

    function getUsdValue(uint256 tokenAmount) public view returns (uint256) {
        (, int256 price,,,) = priceFeed.latestRoundData();
        require(price > 0, "Engine: invalid price");
        return (uint256(price) * ADDITIONAL_FEED_PRECISION * tokenAmount) / PRECISION;
    }

    function getHealthFactor(address user) public view returns (uint256) {
        uint256 debt = s_dscMinted[user];
        if (debt == 0) return type(uint256).max;
        uint256 collateralAdjusted =
            (getUsdValue(s_collateralDeposited[user]) * LIQUIDATION_THRESHOLD) / LIQUIDATION_PRECISION;
        return (collateralAdjusted * PRECISION) / debt;
    }

    function getCollateralBalance(address user) external view returns (uint256) {
        return s_collateralDeposited[user];
    }

    function getDebt(address user) external view returns (uint256) {
        return s_dscMinted[user];
    }

    function version() external pure virtual returns (uint256) {
        return 1;
    }

    function _revertIfHealthFactorBroken(address user) internal view {
        uint256 healthFactor = getHealthFactor(user);
        if (healthFactor < MIN_HEALTH_FACTOR) revert Engine__BreaksHealthFactor(healthFactor);
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}
