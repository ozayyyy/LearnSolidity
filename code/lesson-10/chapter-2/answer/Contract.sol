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
        balances[msg.sender] = supply;
        _checkpoint(msg.sender);
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        require(balances[msg.sender] >= amount, "insufficient balance");
        balances[msg.sender] -= amount;
        balances[to] += amount;
        _checkpoint(msg.sender);
        _checkpoint(to);
        return true;
    }

    function getPastVotes(address account, uint256 blockNumber) public view returns (uint256) {
        require(blockNumber < block.number, "block not yet past");
        Checkpoint[] storage list = checkpoints[account];
        for (uint256 i = list.length; i > 0; i--) {
            if (list[i - 1].blockNumber <= blockNumber) return list[i - 1].votes;
        }
        return 0;
    }

    function createProposal() external returns (uint256 id) {
        id = proposalCount++;
        proposals[id] = Proposal(block.number, 0, true);
    }

    function castVote(uint256 id) external {
        Proposal storage proposal = proposals[id];
        require(proposal.exists, "no proposal");
        require(!hasVoted[id][msg.sender], "already voted");
        uint256 weight = getPastVotes(msg.sender, proposal.snapshotBlock);
        require(weight > 0, "no snapshot weight");
        hasVoted[id][msg.sender] = true;
        proposal.forVotes += weight;
    }

    function _checkpoint(address account) internal {
        Checkpoint[] storage list = checkpoints[account];
        if (list.length > 0 && list[list.length - 1].blockNumber == block.number) {
            list[list.length - 1].votes = balances[account];
        } else {
            list.push(Checkpoint(block.number, balances[account]));
        }
    }
}
