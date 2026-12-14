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

    DelegationToken internal token;
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);

    function setUp() public {
        token = new DelegationToken(100);
    }

    function testNoVotesUntilDelegated() public {
        require(token.balances(address(this)) == 100, "balance");
        require(token.votingPower(address(this)) == 0, "no votes yet");
        token.delegate(address(this));
        require(token.votingPower(address(this)) == 100, "self-delegated");
    }

    function testRedelegateMovesPower() public {
        token.delegate(alice);
        require(token.votingPower(alice) == 100, "alice has power");
        token.delegate(bob);
        require(token.votingPower(alice) == 0, "alice loses power");
        require(token.votingPower(bob) == 100, "bob gains power");
    }

    function testTransferShiftsPower() public {
        token.delegate(alice);
        vm.prank(bob);
        token.delegate(bob);
        token.transfer(bob, 30);
        require(token.votingPower(alice) == 70, "sender delegate reduced");
        require(token.votingPower(bob) == 30, "receiver delegate increased");
    }

    function testUndelegateRemovesPower() public {
        token.delegate(alice);
        token.delegate(address(0));
        require(token.votingPower(alice) == 0, "power gone");
        require(token.balances(address(this)) == 100, "balance untouched");
    }

}
