// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title WETH
/// @notice Assignment 12: Wrapped Ethereum. Deposit ETH to mint WETH 1:1;
///         withdraw burns WETH and returns the same amount of ETH.
///         Invariant: totalSupply() == ETH held by this contract.
contract WETH is ERC20 {
    error WETH__WithdrawFailed();

    event Deposit(address indexed account, uint256 amount);
    event Withdrawal(address indexed account, uint256 amount);

    constructor() ERC20("Wrapped Ether", "WETH") {}

    function deposit() public payable {
        _mint(msg.sender, msg.value);
        emit Deposit(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external {
        _burn(msg.sender, amount); // reverts if balance is too low
        (bool success,) = payable(msg.sender).call{value: amount}("");
        if (!success) revert WETH__WithdrawFailed();
        emit Withdrawal(msg.sender, amount);
    }

    receive() external payable {
        deposit();
    }
}
