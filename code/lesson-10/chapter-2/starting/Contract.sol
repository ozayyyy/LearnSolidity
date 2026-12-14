// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SnapshotVotes {
    struct Checkpoint {
        uint256 blockNumber;
        uint256 votes;
    }
    struct Proposal {
        uint256 snapshotBlock;
        uint256 forVotes;
        bool exists;
    }

    mapping(address => uint256) public balances;
    mapping(address => Checkpoint[]) internal checkpoints;
    mapping(uint256 => Proposal) public proposals;
    mapping(uint256 => mapping(address => bool)) public hasVoted;
    uint256 public proposalCount;

    constructor(uint256 supply) {
        // TODO: mint supply to deployer and checkpoint it.
        supply;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        // TODO: move balance; checkpoint both sides.
        to; amount;
        revert("TODO");
    }

    function getPastVotes(address account, uint256 blockNumber) public view returns (uint256) {
        // TODO: past blocks only; latest checkpoint at or before blockNumber.
        account; blockNumber;
        revert("TODO");
    }

    function createProposal() external returns (uint256 id) {
        // TODO: store snapshot block, return the new id.
        revert("TODO");
    }

    function castVote(uint256 id) external {
        // TODO: add caller's snapshot weight once.
        id;
        revert("TODO");
    }
}
