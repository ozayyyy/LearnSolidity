// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract MintLog {
    address public owner;
    uint256 public mintCounter;
    mapping(address => bool) public isVerified;

    event Minted(address indexed minter, uint256 indexed tokenId);
    event VerificationChanged(address indexed account, bool verified);

    constructor() {
        owner = msg.sender;
    }

    function mint() public returns (uint256 tokenId) {
        // TODO 1: increment mintCounter, emit Minted(msg.sender, new id),
        // and return the new id.
        return 0;
    }

    function setVerified(address account, bool verified) public {
        // TODO 2: owner only; store the flag and emit VerificationChanged.
    }
}
