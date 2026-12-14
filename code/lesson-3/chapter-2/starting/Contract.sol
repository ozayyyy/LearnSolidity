// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by production multisig designs (e.g. Safe).
// NOT production code: do not deploy with real funds.

contract MultisigWallet {
    address[] public owners;
    mapping(address => bool) public isOwner;
    uint256 public threshold;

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

    function getOwners() external view returns (address[] memory) { return owners; }
    function ownerCount() external view returns (uint256) { return owners.length; }

    struct Proposal { address to; uint256 value; bytes data; bool executed; uint256 confirmations; }
    Proposal[] public proposals;

    event ProposalCreated(uint256 indexed id, address indexed to, uint256 value);

    modifier onlyOwner() { require(isOwner[msg.sender], "not owner"); _; }

    function proposalCount() external view returns (uint256) { return proposals.length; }

    function getProposal(uint256 id) external view
        returns (address, uint256, bytes memory, bool, uint256)
    {
        Proposal storage p = proposals[id];
        return (p.to, p.value, p.data, p.executed, p.confirmations);
    }

    function propose(address to, uint256 value, bytes calldata data)
        external onlyOwner returns (uint256)
    {
        // TODO(1): reject the zero address as target.
        // TODO(2): store a new Proposal (not executed, 0 confirmations)
        //          and return its id (its index in the array).
        // TODO(3): emit ProposalCreated with the new id.
        to; value; data;
        return 0;
    }
}
