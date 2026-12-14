// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {GatedMint} from "../src/Contract.sol";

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

    function testOwnerIsVerifiedAndCanMint() public {
        GatedMint g = new GatedMint();
        require(g.owner() == address(this), "owner");
        require(g.isVerified(address(this)), "owner verified");
        require(g.mint() == 1, "owner mints");
    }

    function testUnverifiedCannotMint() public {
        GatedMint g = new GatedMint();
        vm.prank(alice);
        vm.expectRevert();
        g.mint();
        g.setVerified(alice, true);
        vm.prank(alice);
        require(g.mint() == 1, "verified alice mints");
    }

    function testNonOwnerCannotVerify() public {
        GatedMint g = new GatedMint();
        vm.prank(alice);
        vm.expectRevert();
        g.setVerified(alice, true);
        require(!g.isVerified(alice), "still unverified");
    }

    function testTransferOwnership() public {
        GatedMint g = new GatedMint();
        vm.expectRevert();
        g.transferOwnership(address(0));
        g.transferOwnership(bob);
        require(g.owner() == bob, "new owner");
        vm.expectRevert();
        g.setVerified(alice, true);
        vm.prank(bob);
        g.setVerified(alice, true);
        require(g.isVerified(alice), "new owner can verify");
    }
}
