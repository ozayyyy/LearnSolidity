// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SmartAccount {
    address public owner;
    address public entryPoint;

    constructor(address entryPoint_) {
        // TODO: record the deployer as owner and store the entry point.
        entryPoint_;
    }

    function execute(address target, uint256 value, bytes calldata data)
        external
        returns (bytes memory)
    {
        // TODO: only owner/entryPoint may execute; forward value+data; revert on failure.
        target; value; data;
        revert("TODO");
    }

    receive() external payable {}
}
