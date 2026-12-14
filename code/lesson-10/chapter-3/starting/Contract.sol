// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract Timelock {
    uint256 public constant DELAY = 2 days;
    address public admin;
    mapping(bytes32 => bool) public queued;

    constructor() {
        // TODO: record the deployer as admin.
    }

    function queue(address target, uint256 value, bytes calldata data)
        external
        returns (bytes32 id, uint256 eta)
    {
        // TODO: admin only; eta = now + DELAY; store action hash.
        target; value; data;
        revert("TODO");
    }

    function execute(address target, uint256 value, bytes calldata data, uint256 eta)
        external
    {
        // TODO: require queued and delay passed; unqueue; execute.
        target; value; data; eta;
        revert("TODO");
    }

    function cancel(bytes32 id) external {
        // TODO: admin only; remove from queue.
        id;
        revert("TODO");
    }

    receive() external payable {}
}
