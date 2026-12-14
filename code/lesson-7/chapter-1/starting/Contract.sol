// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract BridgeLock {
    mapping(address => uint256) public locked;
    uint256 public totalLocked;
    uint256 public nextNonce;

    event Locked(address indexed sender, uint256 amount, uint256 nonce);

    function deposit() external payable {
        // TODO 1: revert on zero value, credit locked[msg.sender] and
        // totalLocked, assign the current nonce, increment nextNonce,
        // and emit Locked.
    }

    function lockedOf(address user) external view returns (uint256) {
        // TODO 2: return the user's locked balance.
        return 0;
    }
}
