// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {OwnerRegistry} from "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert() external;
    function deal(address, uint256) external;
}

contract ContractTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address alice = address(0xA11CE);
    address bob = address(0xB0B);

    function testDeployerIsFirstOwner() public {
        OwnerRegistry r = new OwnerRegistry();
        require(r.admin() == address(this), "admin");
        require(r.isOwner(address(this)), "deployer is owner");
        require(r.ownerCount() == 1, "one owner");
        require(!r.isVerified(alice), "unverified by default");
    }

    function testAddAndRemoveOwner() public {
        OwnerRegistry r = new OwnerRegistry();
        r.addOwner(alice);
        require(r.isOwner(alice), "alice added");
        require(r.ownerCount() == 2, "two owners");
        r.removeOwner(alice);
        require(!r.isOwner(alice), "alice removed");
        require(r.ownerCount() == 1, "back to one");
    }

    function testDuplicateAndLastOwnerRevert() public {
        OwnerRegistry r = new OwnerRegistry();
        vm.expectRevert();
        r.addOwner(address(this));
        vm.expectRevert();
        r.removeOwner(address(this));
        vm.expectRevert();
        r.removeOwner(bob);
    }

    function testVerifiedFlagAndAdminGate() public {
        OwnerRegistry r = new OwnerRegistry();
        r.setVerified(alice, true);
        require(r.isVerified(alice), "verified");
        r.setVerified(alice, false);
        require(!r.isVerified(alice), "unverified again");
        vm.prank(alice);
        vm.expectRevert();
        r.addOwner(bob);
        vm.prank(alice);
        vm.expectRevert();
        r.setVerified(alice, true);
    }
}
