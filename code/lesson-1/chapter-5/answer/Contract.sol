// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract GatedMint {
    address public owner;
    uint256 public maxSupply = 100;
    uint256 public mintCounter;
    mapping(address => bool) public isVerified;

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    modifier onlyVerified() {
        require(isVerified[msg.sender], "not verified");
        _;
    }

    constructor() {
        owner = msg.sender;
        isVerified[msg.sender] = true;
    }

    function setVerified(address account, bool verified) public onlyOwner {
        isVerified[account] = verified;
    }

    function transferOwnership(address newOwner) public onlyOwner {
        require(newOwner != address(0), "zero owner");
        owner = newOwner;
    }

    function mint() public onlyVerified returns (uint256 tokenId) {
        require(mintCounter < maxSupply, "sold out");
        mintCounter += 1;
        return mintCounter;
    }
}
