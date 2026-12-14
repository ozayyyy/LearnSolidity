// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract RegistryBook {
    struct Entry {
        address account;
        string label;
        uint256 score;
        bool active;
    }

    Entry[] public entries;

    function addEntry(address account, string memory label, uint256 score)
        public
        returns (uint256 id)
    {
        // TODO 1: revert for the zero address, push an active Entry, and
        // return its index.
        return 0;
    }

    function entryCount() public view returns (uint256) {
        // TODO 2: return entries.length.
        return 0;
    }

    function getEntry(uint256 id)
        public
        view
        returns (address account, string memory label, uint256 score, bool active)
    {
        // TODO 3: revert if id is out of range, otherwise return all fields.
        return (address(0), "", 0, false);
    }

    function deactivate(uint256 id) public {
        // TODO 4: revert if id is out of range, otherwise set active to false.
    }
}
