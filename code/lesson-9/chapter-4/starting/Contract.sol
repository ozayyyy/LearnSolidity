// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract BatchAccount {
    struct Call {
        address target;
        uint256 value;
        bytes data;
    }

    address public owner;

    constructor() {
        // TODO: record the deployer as owner.
    }

    function executeBatch(Call[] calldata calls) external {
        // TODO: owner only; non-empty; run each call; revert all if any fails.
        calls;
        revert("TODO");
    }

    receive() external payable {}
}
