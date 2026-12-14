// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract MessageInbox {
    address public relayer;
    mapping(bytes32 => bool) public processed;
    mapping(address => uint256) public balances;
    uint256 public totalMinted;

    event MessageProcessed(bytes32 indexed messageId, address indexed to, uint256 amount);

    constructor(address relayer_) {
        require(relayer_ != address(0), "zero relayer");
        relayer = relayer_;
    }

    /// @notice Execute a cross-chain message exactly once. Delivery may be
    /// retried, so the processed registry is what prevents double-minting.
    function processMessage(bytes32 messageId, address to, uint256 amount) external {
        require(msg.sender == relayer, "only relayer");
        require(to != address(0), "zero recipient");
        require(amount > 0, "zero amount");
        require(!processed[messageId], "already processed");
        processed[messageId] = true;
        balances[to] += amount;
        totalMinted += amount;
        emit MessageProcessed(messageId, to, amount);
    }

    function isProcessed(bytes32 messageId) external view returns (bool) {
        return processed[messageId];
    }
}
