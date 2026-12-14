// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {GuardianBridge} from "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert() external;
    function deal(address, uint256) external;
}

contract ContractTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    address internal relayer = address(0x8E1A7E5);

    address internal g1 = address(0x611);
    address internal g2 = address(0x622);
    address internal g3 = address(0x633);
    bytes32 internal msg1 = keccak256("guarded-1");

    function deployBridge() internal returns (GuardianBridge) {
        address[] memory guardians = new address[](3);
        guardians[0] = g1;
        guardians[1] = g2;
        guardians[2] = g3;
        return new GuardianBridge(guardians, 2);
    }

    function testBelowThresholdCannotExecute() public {
        GuardianBridge bridge = deployBridge();
        vm.prank(g1);
        bridge.approve(msg1);
        vm.expectRevert();
        bridge.execute(msg1, alice, 100);
        require(bridge.totalMinted() == 0, "nothing minted");
    }

    function testThresholdExecutesOnce() public {
        GuardianBridge bridge = deployBridge();
        vm.prank(g1);
        bridge.approve(msg1);
        vm.prank(g2);
        bridge.approve(msg1);
        bridge.execute(msg1, alice, 100);
        require(bridge.balances(alice) == 100, "minted at threshold");
        vm.expectRevert();
        bridge.execute(msg1, alice, 100);
    }

    function testDoubleApprovalReverts() public {
        GuardianBridge bridge = deployBridge();
        vm.prank(g1);
        bridge.approve(msg1);
        vm.expectRevert();
        vm.prank(g1);
        bridge.approve(msg1);
        require(bridge.approvalCount(msg1) == 1, "counted once");
    }

    function testNonGuardianCannotApprove() public {
        GuardianBridge bridge = deployBridge();
        vm.expectRevert();
        vm.prank(alice);
        bridge.approve(msg1);
    }

    function testBadGuardianSetReverts() public {
        address[] memory dup = new address[](2);
        dup[0] = g1;
        dup[1] = g1;
        vm.expectRevert();
        new GuardianBridge(dup, 2);
        address[] memory ok = new address[](1);
        ok[0] = g1;
        vm.expectRevert();
        new GuardianBridge(ok, 2);
    }
}
