// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract DelegationToken {
    mapping(address => uint256) public balances;
    mapping(address => address) public delegates;
    mapping(address => uint256) public votingPower;

    constructor(uint256 supply) {
        // TODO: mint the supply to the deployer.
        supply;
    }

    function delegate(address delegatee) external {
        // TODO: move the caller's balance worth of power to the new delegate.
        delegatee;
        revert("TODO");
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        // TODO: move balance and shift voting power between delegates.
        to; amount;
        revert("TODO");
    }
}
