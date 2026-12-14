// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by production multisig designs (e.g. Safe).
// NOT production code: do not deploy with real funds.

contract MultisigWallet {
    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public threshold;

    struct Proposal { address to; uint256 value; bytes data; bool executed; uint256 confirmations; }
    Proposal[] public proposals;
    mapping(uint256 => mapping(address => bool)) public hasConfirmed;

    event ProposalCreated(uint256 indexed id, address indexed to, uint256 value);
    event Confirmed(uint256 indexed id, address indexed owner);
    event Executed(uint256 indexed id);

    constructor(address[] memory _owners, uint256 _threshold) {
        require(_owners.length > 0, "no owners");
        require(_threshold > 0 && _threshold <= _owners.length, "bad threshold");
        for (uint256 i = 0; i < _owners.length; i++) {
            address owner = _owners[i];
            require(owner != address(0), "zero owner");
            require(!isOwner[owner], "duplicate owner");
            isOwner[owner] = true;
            owners.push(owner);
        }
        threshold = _threshold;
    }

    modifier onlyOwner() { require(isOwner[msg.sender], "not owner"); _; }

    function getOwners() external view returns (address[] memory) { return owners; }
    function ownerCount() external view returns (uint256) { return owners.length; }
    function proposalCount() external view returns (uint256) { return proposals.length; }

    function getProposal(uint256 id) external view
        returns (address, uint256, bytes memory, bool, uint256)
    {
        Proposal storage p = proposals[id];
        return (p.to, p.value, p.data, p.executed, p.confirmations);
    }

    function propose(address to, uint256 value, bytes calldata data)
        external onlyOwner returns (uint256 id)
    {
        require(to != address(0), "zero target");
        id = proposals.length;
        proposals.push(Proposal(to, value, data, false, 0));
        emit ProposalCreated(id, to, value);
    }

    function confirm(uint256 id) external onlyOwner {
        require(id < proposals.length, "no proposal");
        Proposal storage p = proposals[id];
        require(!p.executed, "already executed");
        require(!hasConfirmed[id][msg.sender], "already confirmed");
        hasConfirmed[id][msg.sender] = true;
        p.confirmations += 1;
        emit Confirmed(id, msg.sender);
    }

    receive() external payable {}

    function execute(uint256 id) external onlyOwner {
        require(id < proposals.length, "no proposal");
        Proposal storage p = proposals[id];
        require(!p.executed, "already executed");
        require(p.confirmations >= threshold, "threshold not reached");
        p.executed = true; // mark first: blocks re-entrant re-execution
        (bool ok, ) = p.to.call{value: p.value}(p.data);
        require(ok, "call failed");
        emit Executed(id);
    }

    event OwnerSetChanged(address indexed owner, bool added);
    event ThresholdChanged(uint256 threshold);

    modifier onlySelf() { require(msg.sender == address(this), "only via multisig"); _; }

    function addOwner(address newOwner) external onlySelf {
        // TODO(1): reject zero address and existing owners, then add the
        //          owner and emit OwnerSetChanged(newOwner, true).
        newOwner;
    }

    function removeOwner(address owner) external onlySelf {
        // TODO(2): require owner exists, is not the last owner, and the
        //          threshold still fits after removal.
        // TODO(3): clear isOwner, swap-and-pop from owners, emit the event.
        owner;
    }

    function changeThreshold(uint256 newThreshold) external onlySelf {
        // TODO(4): require 1 <= newThreshold <= owner count, store it,
        //          and emit ThresholdChanged.
        newThreshold;
    }
}
