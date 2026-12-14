// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract OwnerRegistry {
    address public admin;
    mapping(address => bool) public isOwner;
    mapping(address => bool) public isVerified;
    uint256 public ownerCount;

    constructor() {
        admin = msg.sender;
        isOwner[msg.sender] = true;
        ownerCount = 1;
    }

    function addOwner(address account) public {
        require(msg.sender == admin, "not admin");
        require(account != address(0), "zero account");
        require(!isOwner[account], "already an owner");
        isOwner[account] = true;
        ownerCount += 1;
    }

    function removeOwner(address account) public {
        require(msg.sender == admin, "not admin");
        require(isOwner[account], "not an owner");
        require(ownerCount > 1, "cannot remove last owner");
        isOwner[account] = false;
        ownerCount -= 1;
    }

    function setVerified(address account, bool verified) public {
        require(msg.sender == admin, "not admin");
        isVerified[account] = verified;
    }
}
