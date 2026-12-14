// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SafeVault {
    mapping(address => uint256) public balances;
    uint256 public totalLiabilities;
    bool internal locked;

    function deposit() external payable {
        require(msg.value > 0, "zero deposit");
        balances[msg.sender] += msg.value;
        totalLiabilities += msg.value;
    }

    function withdraw(uint256 amount) external {
        require(!locked, "reentrant call");
        require(balances[msg.sender] >= amount, "insufficient balance");
        locked = true;
        // Effects first: state is final before untrusted code runs.
        balances[msg.sender] -= amount;
        totalLiabilities -= amount;
        (bool ok, ) = msg.sender.call{value: amount}("");
        locked = false;
        require(ok, "withdraw failed");
    }
}
