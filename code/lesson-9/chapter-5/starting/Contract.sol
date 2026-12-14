// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SponsorshipPaymaster {
    address public entryPoint;
    mapping(address => uint256) public budget;
    mapping(address => address) public sponsorOf;

    constructor(address entryPoint_) {
        // TODO: store the entry point.
        entryPoint_;
    }

    function deposit() external payable {
        // TODO: credit the caller's budget.
        revert("TODO");
    }

    function approveAccount(address account) external {
        // TODO: record the caller as the account's sponsor.
        account;
        revert("TODO");
    }

    function validateAndCharge(address account, uint256 gasCost)
        external
        returns (address sponsor)
    {
        // TODO: entry point only; check sponsor + budget; deduct; return sponsor.
        account; gasCost;
        revert("TODO");
    }

    function withdrawBudget(uint256 amount) external {
        // TODO: check budget, deduct, then send.
        amount;
        revert("TODO");
    }
}
