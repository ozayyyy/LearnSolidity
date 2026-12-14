// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {BridgeLock} from "../src/Contract.sol";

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

    function testDepositLocksAndCounts() public {
        BridgeLock bridge = new BridgeLock();
        vm.deal(alice, 10 ether);
        vm.prank(alice);
        bridge.deposit{value: 3 ether}();
        require(bridge.lockedOf(alice) == 3 ether, "locked balance");
        require(bridge.totalLocked() == 3 ether, "total locked");
        require(bridge.nextNonce() == 1, "nonce advanced");
        require(address(bridge).balance == 3 ether, "custody");
    }

    function testDepositsAccumulatePerUser() public {
        BridgeLock bridge = new BridgeLock();
        vm.deal(alice, 10 ether);
        vm.deal(bob, 10 ether);
        vm.prank(alice);
        bridge.deposit{value: 1 ether}();
        vm.prank(bob);
        bridge.deposit{value: 2 ether}();
        vm.prank(alice);
        bridge.deposit{value: 4 ether}();
        require(bridge.lockedOf(alice) == 5 ether, "alice total");
        require(bridge.lockedOf(bob) == 2 ether, "bob total");
        require(bridge.totalLocked() == 7 ether, "grand total");
        require(bridge.nextNonce() == 3, "three locks numbered");
    }

    function testZeroDepositReverts() public {
        BridgeLock bridge = new BridgeLock();
        vm.expectRevert();
        bridge.deposit{value: 0}();
    }
}
