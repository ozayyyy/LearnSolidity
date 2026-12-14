// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {LessonToken} from "../src/Contract.sol";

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

    function testOwnerMintsAndSupplyGrows() public {
        LessonToken t = new LessonToken(1000);
        require(t.owner() == address(this), "owner");
        t.mint(alice, 500);
        require(t.balanceOf(alice) == 500, "minted balance");
        require(t.totalSupply() == 1500, "supply grew");
        vm.prank(alice);
        vm.expectRevert();
        t.mint(alice, 1);
    }

    function testBurnReducesSupply() public {
        LessonToken t = new LessonToken(1000);
        t.transfer(alice, 300);
        vm.prank(alice);
        t.burn(120);
        require(t.balanceOf(alice) == 180, "balance after burn");
        require(t.totalSupply() == 880, "supply shrank");
        vm.prank(alice);
        vm.expectRevert();
        t.burn(181);
    }

    function testPauseBlocksMovement() public {
        LessonToken t = new LessonToken(1000);
        t.approve(alice, 100);
        t.setPaused(true);
        require(t.paused(), "paused flag");
        vm.expectRevert();
        t.transfer(bob, 10);
        vm.prank(alice);
        vm.expectRevert();
        t.transferFrom(address(this), bob, 10);
        vm.expectRevert();
        t.mint(bob, 10);
        vm.expectRevert();
        t.burn(10);
        t.setPaused(false);
        require(t.transfer(bob, 10), "works after unpause");
    }

    function testBlacklistBlocksSendAndReceive() public {
        LessonToken t = new LessonToken(1000);
        t.transfer(alice, 200);
        t.setBlacklisted(alice, true);
        require(t.blacklisted(alice), "flag set");
        vm.prank(alice);
        vm.expectRevert();
        t.transfer(bob, 10);
        vm.expectRevert();
        t.transfer(alice, 10);
        vm.expectRevert();
        t.mint(alice, 10);
        t.setBlacklisted(alice, false);
        vm.prank(alice);
        require(t.transfer(bob, 10), "works after unblacklist");
    }

    function testOnlyOwnerControlsAdmin() public {
        LessonToken t = new LessonToken(1000);
        vm.prank(alice);
        vm.expectRevert();
        t.setPaused(true);
        vm.prank(alice);
        vm.expectRevert();
        t.setBlacklisted(bob, true);
        require(!t.paused(), "not paused");
        require(!t.blacklisted(bob), "not blacklisted");
    }
}
