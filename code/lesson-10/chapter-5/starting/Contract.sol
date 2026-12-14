// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SafeVault {
    mapping(address => uint256) public balances;
    uint256 public totalLiabilities;
    bool internal locked;

    function deposit() external payable {
        // TODO: credit balance and totalLiabilities.
        revert("TODO");
    }

    function withdraw(uint256 amount) external {
        // TODO: checks, effects, then interaction; guard with the lock.
        amount;
        revert("TODO");
    }
}
