// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SessionAccount {
    struct Session {
        uint256 cap;
        uint256 spent;
        uint256 expiry;
        bool active;
    }

    address public owner;
    mapping(address => Session) public sessions;

    constructor() {
        // TODO: record the deployer as owner.
    }

    function addSession(address key, uint256 cap, uint256 expiry) external {
        // TODO: owner only; expiry in the future; store a fresh session.
        key; cap; expiry;
        revert("TODO");
    }

    function revokeSession(address key) external {
        // TODO: owner only; deactivate the session.
        key;
        revert("TODO");
    }

    function executeWithSession(address target, uint256 value, bytes calldata data) external {
        // TODO: check active, expiry and cap; record spend; execute.
        target; value; data;
        revert("TODO");
    }

    receive() external payable {}
}
