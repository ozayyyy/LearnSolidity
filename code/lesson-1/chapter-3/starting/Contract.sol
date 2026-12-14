// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract OwnerRegistry {
    address public admin;
    mapping(address => bool) public isOwner;
    mapping(address => bool) public isVerified;
    uint256 public ownerCount;

    constructor() {
        // TODO 1: set admin to msg.sender, mark msg.sender as an owner,
        // and set ownerCount to 1.
    }

    function addOwner(address account) public {
        // TODO 2: admin only; reject zero address and existing owners;
        // mark the account as owner and increment ownerCount.
    }

    function removeOwner(address account) public {
        // TODO 3: admin only; reject non-owners and removing the last
        // owner; unmark the account and decrement ownerCount.
    }

    function setVerified(address account, bool verified) public {
        // TODO 4: admin only; store the verified flag for the account.
    }
}
