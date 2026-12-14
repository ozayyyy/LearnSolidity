// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by production multisig designs (e.g. Safe).
// NOT production code: do not deploy with real funds.

contract MultisigWallet {
    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public threshold;

    constructor(address[] memory _owners, uint256 _threshold) {
        // TODO(1): require at least one owner and 1 <= threshold <= owners.
        // TODO(2): store each owner, rejecting the zero address and duplicates.
        // TODO(3): store the threshold.
        _owners; _threshold;
    }

    function getOwners() external view returns (address[] memory) {
        // TODO(4): return the owners array.
        return new address[](0);
    }

    function ownerCount() external view returns (uint256) {
        // TODO(5): return how many owners there are.
        return 0;
    }
}
