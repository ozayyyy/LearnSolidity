// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SponsorshipPaymaster {
    address public entryPoint;
    mapping(address => uint256) public budget;
    mapping(address => address) public sponsorOf;

    constructor(address entryPoint_) {
        entryPoint = entryPoint_;
    }

    function deposit() external payable {
        require(msg.value > 0, "no deposit");
        budget[msg.sender] += msg.value;
    }

    function approveAccount(address account) external {
        sponsorOf[account] = msg.sender;
    }

    function validateAndCharge(address account, uint256 gasCost)
        external
        returns (address sponsor)
    {
        require(msg.sender == entryPoint, "only entry point");
        sponsor = sponsorOf[account];
        require(sponsor != address(0), "account not sponsored");
        require(budget[sponsor] >= gasCost, "insufficient budget");
        budget[sponsor] -= gasCost;
    }

    function withdrawBudget(uint256 amount) external {
        require(budget[msg.sender] >= amount, "insufficient budget");
        budget[msg.sender] -= amount;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "withdraw failed");
    }
}
