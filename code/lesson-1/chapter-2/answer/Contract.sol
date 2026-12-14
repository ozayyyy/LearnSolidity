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
        require(account != address(0), "zero account");
        entries.push(Entry(account, label, score, true));
        return entries.length - 1;
    }

    function entryCount() public view returns (uint256) {
        return entries.length;
    }

    function getEntry(uint256 id)
        public
        view
        returns (address account, string memory label, uint256 score, bool active)
    {
        require(id < entries.length, "entry does not exist");
        Entry memory e = entries[id];
        return (e.account, e.label, e.score, e.active);
    }

    function deactivate(uint256 id) public {
        require(id < entries.length, "entry does not exist");
        entries[id].active = false;
    }
}
