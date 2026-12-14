// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract GatedMint {
    address public owner;
    uint256 public maxSupply = 100;
    uint256 public mintCounter;
    mapping(address => bool) public isVerified;

    modifier onlyOwner() {
        // TODO 2: require msg.sender == owner before running the body.
        _;
    }

    modifier onlyVerified() {
        // TODO 2: require isVerified[msg.sender] before running the body.
        _;
    }

    constructor() {
        // TODO 1: set owner to msg.sender and mark msg.sender verified.
    }

    function setVerified(address account, bool verified) public onlyOwner {
        // TODO 3: store the verified flag for the account.
    }

    function transferOwnership(address newOwner) public onlyOwner {
        // TODO 4: reject the zero address, then replace owner.
    }

    function mint() public onlyVerified returns (uint256 tokenId) {
        // TODO 5: enforce maxSupply, increment mintCounter, return new id.
        return 0;
    }
}
