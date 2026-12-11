// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

/// @title CounterV1
/// @notice Assignment 13: counter behind a UUPS proxy.
/// @dev The proxy holds the storage and the address users interact with;
///      this implementation holds only the code. Because the constructor
///      runs on the implementation (not the proxy), setup happens in
///      initialize(), which can run only once through the proxy.
contract CounterV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    uint256 public value;

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers(); // implementation itself can never be initialized
    }

    function initialize(address owner_, uint256 initialValue) external initializer {
        __Ownable_init(owner_);
        __UUPSUpgradeable_init();
        value = initialValue;
    }

    function setValue(uint256 newValue) external {
        value = newValue;
    }

    function version() external pure virtual returns (uint256) {
        return 1;
    }

    /// @dev UUPS: the upgrade function lives in the implementation, so it
    ///      must be guarded here. Only the owner can upgrade.
    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}
