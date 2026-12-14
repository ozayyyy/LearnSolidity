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
        mintCounter += 1;
        emit Minted(msg.sender, mintCounter);
        return mintCounter;
    }

    function setVerified(address account, bool verified) public {
        require(msg.sender == owner, "not owner");
        isVerified[account] = verified;
        emit VerificationChanged(account, verified);
    }
}
