// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function roll(uint256) external;
    function deal(address, uint256) external;
    function expectRevert() external;
    function sign(uint256, bytes32) external returns (uint8, bytes32, bytes32);
    function addr(uint256) external returns (address);
}

contract ContractTest {
    Vm internal vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    SnapshotVotes internal token;
    address internal bob = address(0xB0B);

    function setUp() public {
        vm.roll(1);
        token = new SnapshotVotes(100);
    }

    function testPastVotesIgnoreLaterTransfers() public {
        vm.roll(2);
        token.transfer(bob, 40);
        vm.roll(3);
        require(token.getPastVotes(address(this), 1) == 100, "block 1 weight");
        require(token.getPastVotes(address(this), 2) == 60, "block 2 weight");
        require(token.getPastVotes(bob, 1) == 0, "bob had none");
        require(token.getPastVotes(bob, 2) == 40, "bob block 2");
    }

    function testVoteUsesSnapshotWeight() public {
        vm.roll(2);
        uint256 id = token.createProposal();
        vm.roll(3);
        token.transfer(bob, 100);
        vm.roll(4);
        token.castVote(id);
        (, uint256 forVotes, ) = token.proposals(id);
        require(forVotes == 100, "snapshot weight counted");
    }

    function testDoubleVoteReverts() public {
        vm.roll(2);
        uint256 id = token.createProposal();
        vm.roll(3);
        token.castVote(id);
        vm.expectRevert();
        token.castVote(id);
    }

    function testCurrentBlockLookupReverts() public {
        vm.roll(2);
        vm.expectRevert();
        token.getPastVotes(address(this), 2);
    }

}
