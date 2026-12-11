// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {DecentralizedStableCoin} from "../../src/14-stable-coin/DecentralizedStableCoin.sol";
import {DSCEngine} from "../../src/14-stable-coin/DSCEngine.sol";
import {MockCollateral} from "../../src/14-stable-coin/MockCollateral.sol";
import {MockV3Aggregator} from "../../src/03-fund-me/MockV3Aggregator.sol";

contract DSCEngineTest is Test {
    DecentralizedStableCoin internal dsc;
    DSCEngine internal engine;
    MockCollateral internal collateral;
    MockV3Aggregator internal feed;

    address internal user = makeAddr("user");
    address internal liquidator = makeAddr("liquidator");

    uint256 internal constant COLLATERAL = 10 ether; // 10 mWETH

    function setUp() public {
        feed = new MockV3Aggregator(8, 2000e8); // ETH = $2,000
        collateral = new MockCollateral();
        dsc = new DecentralizedStableCoin();
        engine = new DSCEngine(address(dsc), address(collateral), address(feed));
        dsc.transferOwnership(address(engine)); // only engine can mint/burn

        collateral.mint(user, 100 ether);
        collateral.mint(liquidator, 100 ether);
    }

    function _depositAndMint(address who, uint256 collateralAmount, uint256 mintAmount) internal {
        vm.startPrank(who);
        collateral.approve(address(engine), collateralAmount);
        engine.depositCollateral(collateralAmount);
        if (mintAmount > 0) engine.mintDsc(mintAmount);
        vm.stopPrank();
    }

    function testDepositAndMintWithinLimit() public {
        // 10 ETH at $2,000 = $20,000 collateral; mint $5,000 DSC.
        _depositAndMint(user, COLLATERAL, 5000 ether);

        assertEq(dsc.balanceOf(user), 5000 ether);
        assertEq(engine.getDebt(user), 5000 ether);
        // Health = ($20,000 * 50%) / $5,000 = 2.0
        assertEq(engine.getHealthFactor(user), 2e18);
    }

    function testMintBeyondHealthFactorReverts() public {
        vm.startPrank(user);
        collateral.approve(address(engine), COLLATERAL);
        engine.depositCollateral(COLLATERAL);
        // Max mint is $10,000 (50% of $20,000); $10,001 breaks health factor.
        vm.expectRevert();
        engine.mintDsc(10_001 ether);
        vm.stopPrank();
    }

    function testPriceDropLowersHealthFactor() public {
        _depositAndMint(user, COLLATERAL, 5000 ether);
        assertEq(engine.getHealthFactor(user), 2e18);

        feed.updateAnswer(800e8); // ETH drops $2,000 -> $800
        // Collateral now $8,000; health = ($8,000 * 50%) / $5,000 = 0.8 < 1
        assertEq(engine.getHealthFactor(user), 0.8e18);
    }

    function testLiquidationAfterPriceDrop() public {
        _depositAndMint(user, COLLATERAL, 5000 ether);
        feed.updateAnswer(800e8); // health factor 0.8, liquidatable

        // Liquidator gets DSC by opening his own healthy position at new price.
        _depositAndMint(liquidator, 50 ether, 5000 ether);

        vm.startPrank(liquidator);
        dsc.approve(address(engine), 1000 ether);
        uint256 collateralBefore = collateral.balanceOf(liquidator);
        engine.liquidate(user, 1000 ether); // repay $1,000 of user's debt
        vm.stopPrank();

        // Seized: $1,000 / $800 = 1.25 ETH + 10% bonus = 1.375 ETH
        assertEq(collateral.balanceOf(liquidator) - collateralBefore, 1.375 ether);
        assertEq(engine.getDebt(user), 4000 ether);
        assertEq(engine.getCollateralBalance(user), COLLATERAL - 1.375 ether);
    }

    function testHealthyPositionCannotBeLiquidated() public {
        _depositAndMint(user, COLLATERAL, 5000 ether); // health 2.0
        vm.prank(liquidator);
        vm.expectRevert(DSCEngine.DSCEngine__HealthFactorOk.selector);
        engine.liquidate(user, 1000 ether);
    }

    function testBurnDscReducesDebt() public {
        _depositAndMint(user, COLLATERAL, 5000 ether);
        vm.startPrank(user);
        dsc.approve(address(engine), 2000 ether);
        engine.burnDsc(2000 ether);
        vm.stopPrank();
        assertEq(engine.getDebt(user), 3000 ether);
        assertEq(dsc.balanceOf(user), 3000 ether);
    }
}
