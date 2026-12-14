// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model (Safe-inspired). NOT production: do not deploy.
contract MultisigWallet {
    address[] public owners;
    mapping(address => bool) public isOwner; uint256 public threshold;
    struct Proposal { address to; uint256 value; bytes data; bool executed; uint256 confirmations; }
    Proposal[] public proposals;
    mapping(uint256 => mapping(address => bool)) public hasConfirmed;
    event ProposalCreated(uint256 indexed id, address indexed to, uint256 value);
    event Confirmed(uint256 indexed id, address indexed owner);
    event Executed(uint256 indexed id);
    event OwnerSetChanged(address indexed owner, bool added);
    event ThresholdChanged(uint256 threshold);
    constructor(address[] memory _owners, uint256 _threshold) {
        require(_owners.length > 0, "no owners");
        require(_threshold > 0 && _threshold <= _owners.length, "bad threshold");
        for (uint256 i = 0; i < _owners.length; i++) {
            require(_owners[i] != address(0) && !isOwner[_owners[i]], "bad owner");
            isOwner[_owners[i]] = true;
            owners.push(_owners[i]);
        }
        threshold = _threshold;
    }
    modifier onlyOwner() { require(isOwner[msg.sender], "not owner"); _; }
    // Rotation only via a proposal the wallet makes to itself (see below).
    modifier onlySelf() { require(msg.sender == address(this), "only via multisig"); _; }
    function getOwners() external view returns (address[] memory) { return owners; }
    function ownerCount() external view returns (uint256) { return owners.length; }
    function proposalCount() external view returns (uint256) { return proposals.length; }
    function getProposal(uint256 id) external view returns (address, uint256, bytes memory, bool, uint256) {
        Proposal storage p = proposals[id];
        return (p.to, p.value, p.data, p.executed, p.confirmations);
    }
    function propose(address to, uint256 value, bytes calldata data) external onlyOwner returns (uint256 id) {
        require(to != address(0), "zero target");
        id = proposals.length;
        proposals.push(Proposal(to, value, data, false, 0));
        emit ProposalCreated(id, to, value);
    }
    function confirm(uint256 id) external onlyOwner {
        require(id < proposals.length, "no proposal");
        Proposal storage p = proposals[id];
        require(!p.executed && !hasConfirmed[id][msg.sender], "cannot confirm");
        hasConfirmed[id][msg.sender] = true;
        p.confirmations += 1;
        emit Confirmed(id, msg.sender);
    }
    receive() external payable {}
    function execute(uint256 id) external onlyOwner {
        require(id < proposals.length, "no proposal");
        Proposal storage p = proposals[id];
        require(!p.executed && p.confirmations >= threshold, "cannot execute");
        p.executed = true; // mark first: blocks re-entrant re-execution
        (bool ok, ) = p.to.call{value: p.value}(p.data);
        require(ok, "call failed");
        emit Executed(id);
    }
    function addOwner(address newOwner) external onlySelf {
        require(newOwner != address(0) && !isOwner[newOwner], "bad owner");
        isOwner[newOwner] = true;
        owners.push(newOwner);
        emit OwnerSetChanged(newOwner, true);
    }
    function removeOwner(address owner) external onlySelf {
        require(isOwner[owner] && owners.length > 1, "cannot remove");
        require(threshold <= owners.length - 1, "lower threshold first");
        isOwner[owner] = false;
        for (uint256 i = 0; i < owners.length; i++) {
            if (owners[i] == owner) { owners[i] = owners[owners.length - 1]; owners.pop(); break; }
        }
        emit OwnerSetChanged(owner, false);
    }
    function changeThreshold(uint256 newThreshold) external onlySelf {
        require(newThreshold > 0 && newThreshold <= owners.length, "bad threshold");
        threshold = newThreshold;
        emit ThresholdChanged(newThreshold);
    }
}
