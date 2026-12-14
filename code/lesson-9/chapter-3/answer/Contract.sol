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
        owner = msg.sender;
    }

    function addSession(address key, uint256 cap, uint256 expiry) external {
        require(msg.sender == owner, "not owner");
        require(expiry > block.timestamp, "expiry in past");
        sessions[key] = Session(cap, 0, expiry, true);
    }

    function revokeSession(address key) external {
        require(msg.sender == owner, "not owner");
        sessions[key].active = false;
    }

    function executeWithSession(address target, uint256 value, bytes calldata data) external {
        Session storage session = sessions[msg.sender];
        require(session.active, "no session");
        require(block.timestamp <= session.expiry, "session expired");
        require(session.spent + value <= session.cap, "over cap");
        session.spent += value; // record spend before calling out
        (bool ok, ) = target.call{value: value}(data);
        require(ok, "call failed");
    }

    receive() external payable {}
}
