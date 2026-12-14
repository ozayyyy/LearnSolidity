// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract DelegationToken {
    mapping(address => uint256) public balances;
    mapping(address => address) public delegates;
    mapping(address => uint256) public votingPower;

    constructor(uint256 supply) {
        balances[msg.sender] = supply;
    }

    function delegate(address delegatee) external {
        address old = delegates[msg.sender];
        delegates[msg.sender] = delegatee;
        _movePower(old, delegatee, balances[msg.sender]);
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        require(balances[msg.sender] >= amount, "insufficient balance");
        balances[msg.sender] -= amount;
        balances[to] += amount;
        _movePower(delegates[msg.sender], delegates[to], amount);
        return true;
    }

    function _movePower(address from, address to, uint256 amount) internal {
        if (from == to || amount == 0) return;
        if (from != address(0)) votingPower[from] -= amount;
        if (to != address(0)) votingPower[to] += amount;
    }
}
