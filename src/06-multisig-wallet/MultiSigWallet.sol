// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title MultiSigWallet
/// @notice Assignment 06: wallet with 3 owners; a payment needs 2 distinct
///         owner approvals before it can execute, and executes only once.
contract MultiSigWallet {
    error MultiSig__InvalidOwners();
    error MultiSig__InvalidThreshold();
    error MultiSig__NotOwner();
    error MultiSig__TxDoesNotExist();
    error MultiSig__AlreadyApproved();
    error MultiSig__NotApproved();
    error MultiSig__AlreadyExecuted();
    error MultiSig__NotEnoughApprovals();
    error MultiSig__ExecutionFailed();

    event Deposit(address indexed sender, uint256 amount);
    event TransactionSubmitted(uint256 indexed txId, address indexed to, uint256 value);
    event TransactionApproved(uint256 indexed txId, address indexed owner);
    event ApprovalRevoked(uint256 indexed txId, address indexed owner);
    event TransactionExecuted(uint256 indexed txId);

    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 approvalCount;
    }

    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public immutable requiredApprovals;

    Transaction[] private s_transactions;
    mapping(uint256 => mapping(address => bool)) public hasApproved;

    constructor(address[] memory owners_, uint256 requiredApprovals_) {
        if (owners_.length == 0) revert MultiSig__InvalidOwners();
        if (requiredApprovals_ == 0 || requiredApprovals_ > owners_.length) {
            revert MultiSig__InvalidThreshold();
        }
        for (uint256 i = 0; i < owners_.length; i++) {
            address owner = owners_[i];
            if (owner == address(0) || isOwner[owner]) revert MultiSig__InvalidOwners();
            isOwner[owner] = true;
            owners.push(owner);
        }
        requiredApprovals = requiredApprovals_;
    }

    modifier onlyOwner() {
        if (!isOwner[msg.sender]) revert MultiSig__NotOwner();
        _;
    }

    modifier txExists(uint256 txId) {
        if (txId >= s_transactions.length) revert MultiSig__TxDoesNotExist();
        _;
    }

    function submitTransaction(address to, uint256 value, bytes calldata data)
        external
        onlyOwner
        returns (uint256 txId)
    {
        txId = s_transactions.length;
        s_transactions.push(Transaction({to: to, value: value, data: data, executed: false, approvalCount: 0}));
        emit TransactionSubmitted(txId, to, value);
    }

    function approveTransaction(uint256 txId) external onlyOwner txExists(txId) {
        Transaction storage txn = s_transactions[txId];
        if (txn.executed) revert MultiSig__AlreadyExecuted();
        if (hasApproved[txId][msg.sender]) revert MultiSig__AlreadyApproved();
        hasApproved[txId][msg.sender] = true;
        txn.approvalCount++;
        emit TransactionApproved(txId, msg.sender);
    }

    function revokeApproval(uint256 txId) external onlyOwner txExists(txId) {
        Transaction storage txn = s_transactions[txId];
        if (txn.executed) revert MultiSig__AlreadyExecuted();
        if (!hasApproved[txId][msg.sender]) revert MultiSig__NotApproved();
        hasApproved[txId][msg.sender] = false;
        txn.approvalCount--;
        emit ApprovalRevoked(txId, msg.sender);
    }

    function executeTransaction(uint256 txId) external onlyOwner txExists(txId) {
        Transaction storage txn = s_transactions[txId];
        if (txn.executed) revert MultiSig__AlreadyExecuted();
        if (txn.approvalCount < requiredApprovals) revert MultiSig__NotEnoughApprovals();

        // Mark executed BEFORE the external call so it can never run twice.
        txn.executed = true;
        (bool success,) = txn.to.call{value: txn.value}(txn.data);
        if (!success) revert MultiSig__ExecutionFailed();
        emit TransactionExecuted(txId);
    }

    function getTransaction(uint256 txId)
        external
        view
        txExists(txId)
        returns (address to, uint256 value, bool executed, uint256 approvalCount)
    {
        Transaction storage txn = s_transactions[txId];
        return (txn.to, txn.value, txn.executed, txn.approvalCount);
    }

    function getOwners() external view returns (address[] memory) {
        return owners;
    }

    function getTransactionCount() external view returns (uint256) {
        return s_transactions.length;
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }
}
