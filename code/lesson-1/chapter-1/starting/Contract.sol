// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract VerifiedCatCollection {
    string public collectionName;
    uint256 public maxSupply;
    uint256 public mintCounter;
    address public owner;

    constructor(string memory name_, uint256 maxSupply_) {
        // TODO 1: revert if maxSupply_ is zero, store name_ and maxSupply_,
        // and set owner to msg.sender.
    }

    function mintOne() public returns (uint256 tokenId) {
        // TODO 2: revert if mintCounter reached maxSupply, otherwise
        // increment mintCounter and return it (first id is 1).
        return 0;
    }

    function remaining() public view returns (uint256) {
        // TODO 3: return maxSupply - mintCounter.
        return 0;
    }
}
