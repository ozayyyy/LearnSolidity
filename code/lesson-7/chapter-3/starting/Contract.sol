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
        // TODO 1: revert if relayer_ is zero, then store it.
    }

    function processMessage(bytes32 messageId, address to, uint256 amount) external {
        // TODO 2: only the relayer; revert if already processed; mark
        // processed BEFORE minting; credit balances and totalMinted;
        // emit MessageProcessed.
    }

    function isProcessed(bytes32 messageId) external view returns (bool) {
        // TODO 3: return whether this message id was already processed.
        return false;
    }
}
