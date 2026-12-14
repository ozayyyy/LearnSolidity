// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract VerifiedCatCollection {
    string public collectionName;
    uint256 public maxSupply;
    uint256 public mintCounter;
    address public owner;

    constructor(string memory name_, uint256 maxSupply_) {
        require(maxSupply_ > 0, "maxSupply is zero");
        collectionName = name_;
        maxSupply = maxSupply_;
        owner = msg.sender;
    }

    function mintOne() public returns (uint256 tokenId) {
        require(mintCounter < maxSupply, "collection sold out");
        mintCounter += 1;
        return mintCounter;
    }

    function remaining() public view returns (uint256) {
        return maxSupply - mintCounter;
    }
}
