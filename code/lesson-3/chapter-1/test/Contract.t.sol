// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MultisigWallet} from "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert() external;
    function deal(address, uint256) external;
}

contract ContractTest {
    Vm internal vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    address internal carol = address(0xCAFE);
    address internal dave = address(0xD00D);

    function _two(address a, address b) internal pure returns (address[] memory o) {
        o = new address[](2); o[0] = a; o[1] = b;
    }

    function testSetup() public {
        MultisigWallet w = new MultisigWallet(_two(alice, bob), 2);
        require(w.threshold() == 2, "threshold");
        require(w.ownerCount() == 2, "count");
        require(w.isOwner(alice) && w.isOwner(bob) && !w.isOwner(carol), "owners");
        require(w.getOwners().length == 2 && w.getOwners()[0] == alice, "list");
    }

    function testZeroThresholdReverts() public {
        vm.expectRevert();
        new MultisigWallet(_two(alice, bob), 0);
    }

    function testThresholdTooHighReverts() public {
        vm.expectRevert();
        new MultisigWallet(_two(alice, bob), 3);
    }

    function testDuplicateOwnerReverts() public {
        vm.expectRevert();
        new MultisigWallet(_two(alice, alice), 1);
    }

    function testZeroOwnerReverts() public {
        vm.expectRevert();
        new MultisigWallet(_two(alice, address(0)), 1);
    }
}
