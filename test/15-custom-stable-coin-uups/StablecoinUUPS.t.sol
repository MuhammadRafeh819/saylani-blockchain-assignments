// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {DecentralizedStableCoin} from "../../src/14-stable-coin/DecentralizedStableCoin.sol";
import {MockCollateral} from "../../src/14-stable-coin/MockCollateral.sol";
import {MockV3Aggregator} from "../../src/03-fund-me/MockV3Aggregator.sol";
import {StablecoinEngineV1} from "../../src/15-custom-stable-coin-uups/StablecoinEngineV1.sol";
import {StablecoinEngineV2} from "../../src/15-custom-stable-coin-uups/StablecoinEngineV2.sol";

contract StablecoinUUPSTest is Test {
    DecentralizedStableCoin internal dsc;
    MockCollateral internal collateral;
    MockV3Aggregator internal feed;
    address internal proxyAddress;
    StablecoinEngineV1 internal engine; // V1 interface at proxy

    address internal owner = makeAddr("owner");
    address internal user = makeAddr("user");
    address internal treasury = makeAddr("treasury");

    function setUp() public {
        feed = new MockV3Aggregator(8, 2000e8); // ETH = $2,000
        collateral = new MockCollateral();
        dsc = new DecentralizedStableCoin();

        StablecoinEngineV1 implementation = new StablecoinEngineV1();
        bytes memory initData =
            abi.encodeCall(StablecoinEngineV1.initialize, (owner, address(dsc), address(collateral), address(feed)));
        ERC1967Proxy proxy = new ERC1967Proxy(address(implementation), initData);
        proxyAddress = address(proxy);
        engine = StablecoinEngineV1(proxyAddress);

        // The proxy (engine) is the only minter of DSC.
        dsc.transferOwnership(proxyAddress);
        collateral.mint(user, 100 ether);
    }

    function _openPosition() internal {
        vm.startPrank(user);
        collateral.approve(proxyAddress, 10 ether);
        engine.depositCollateral(10 ether); // $20,000 collateral
        engine.mintDsc(5000 ether); // V1: fee-free
        vm.stopPrank();
    }

    function _upgradeToV2() internal returns (StablecoinEngineV2) {
        StablecoinEngineV2 implementationV2 = new StablecoinEngineV2();
        bytes memory initData = abi.encodeCall(StablecoinEngineV2.initializeV2, (treasury));
        vm.prank(owner);
        engine.upgradeToAndCall(address(implementationV2), initData);
        return StablecoinEngineV2(proxyAddress);
    }

    function testV1MintIsFeeFree() public {
        _openPosition();
        assertEq(engine.version(), 1);
        assertEq(dsc.balanceOf(user), 5000 ether); // full amount, no fee
        assertEq(dsc.balanceOf(treasury), 0);
        assertEq(engine.getDebt(user), 5000 ether);
    }

    function testUpgradePreservesProxyCollateralAndDebt() public {
        _openPosition();
        StablecoinEngineV2 engineV2 = _upgradeToV2();

        assertEq(address(engineV2), proxyAddress); // same proxy address
        assertEq(engineV2.version(), 2);
        assertEq(engineV2.getCollateralBalance(user), 10 ether); // preserved
        assertEq(engineV2.getDebt(user), 5000 ether); // preserved
        assertEq(engineV2.treasury(), treasury);
    }

    function testV2MintSendsOneDollarFeeToTreasury() public {
        _openPosition();
        StablecoinEngineV2 engineV2 = _upgradeToV2();

        vm.prank(user);
        engineV2.mintDsc(1000 ether);

        assertEq(dsc.balanceOf(treasury), 1 ether); // exactly $1 fee
        assertEq(dsc.balanceOf(user), 5000 ether + 999 ether); // amount - $1
        assertEq(engineV2.getDebt(user), 6000 ether); // debt = full amount
    }

    function testV2MintAtOrBelowFeeReverts() public {
        _openPosition();
        StablecoinEngineV2 engineV2 = _upgradeToV2();

        vm.prank(user);
        vm.expectRevert(StablecoinEngineV2.EngineV2__MintTooSmallForFee.selector);
        engineV2.mintDsc(1 ether);
    }

    function testNonOwnerCannotUpgradeEngine() public {
        StablecoinEngineV2 implementationV2 = new StablecoinEngineV2();
        vm.prank(user);
        vm.expectRevert();
        engine.upgradeToAndCall(address(implementationV2), "");
    }
}
