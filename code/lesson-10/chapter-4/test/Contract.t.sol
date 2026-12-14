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

    StakingRewards internal staking;
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);

    function setUp() public {
        staking = new StakingRewards(1 ether);
        vm.deal(address(this), 1000 ether);
        staking.fundRewards{value: 500 ether}();
        vm.deal(alice, 100 ether);
        vm.deal(bob, 100 ether);
    }

    function testSingleStakerAccruesAndClaims() public {
        vm.prank(alice);
        staking.stake{value: 10 ether}();
        vm.warp(block.timestamp + 10);
        require(staking.earned(alice) == 10 ether, "10s at 1 ETH/s");
        uint256 before = alice.balance;
        vm.prank(alice);
        staking.claim();
        require(alice.balance == before + 10 ether, "claimed");
        require(staking.earned(alice) == 0, "settled");
    }

    function testTwoStakersSplitRewards() public {
        vm.prank(alice);
        staking.stake{value: 10 ether}();
        vm.prank(bob);
        staking.stake{value: 10 ether}();
        vm.warp(block.timestamp + 10);
        require(staking.earned(alice) == 5 ether, "alice half");
        require(staking.earned(bob) == 5 ether, "bob half");
    }

    function testWithdrawReturnsPrincipalKeepsRewards() public {
        vm.prank(alice);
        staking.stake{value: 10 ether}();
        vm.warp(block.timestamp + 10);
        uint256 before = alice.balance;
        vm.prank(alice);
        staking.withdraw(10 ether);
        require(alice.balance == before + 10 ether, "principal back");
        require(staking.earned(alice) == 10 ether, "rewards still claimable");
    }

    function testZeroStakeReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        staking.stake{value: 0}();
    }

}
