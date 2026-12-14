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

    function testSpenderPullsApprovedTokens() public {
        LessonToken t = new LessonToken(1000);
        t.approve(alice, 400);
        vm.prank(alice);
        require(t.transferFrom(address(this), bob, 150), "returns true");
        require(t.balanceOf(address(this)) == 850, "owner debited");
        require(t.balanceOf(bob) == 150, "recipient credited");
        require(t.allowance(address(this), alice) == 250, "allowance consumed");
    }

    function testInsufficientAllowanceReverts() public {
        LessonToken t = new LessonToken(1000);
        t.approve(alice, 100);
        vm.prank(alice);
        vm.expectRevert();
        t.transferFrom(address(this), bob, 101);
        vm.prank(bob);
        vm.expectRevert();
        t.transferFrom(address(this), bob, 1);
    }

    function testAllowanceAboveBalanceCannotOverspend() public {
        LessonToken t = new LessonToken(100);
        t.approve(alice, 500);
        vm.prank(alice);
        vm.expectRevert();
        t.transferFrom(address(this), bob, 101);
        vm.prank(alice);
        require(t.transferFrom(address(this), bob, 100), "spend what exists");
        require(t.allowance(address(this), alice) == 400, "remaining allowance");
    }

    function testZeroAddressesRevert() public {
        LessonToken t = new LessonToken(1000);
        t.approve(alice, 100);
        vm.prank(alice);
        vm.expectRevert();
        t.transferFrom(address(this), address(0), 10);
        vm.prank(alice);
        vm.expectRevert();
        t.transferFrom(address(0), bob, 10);
    }
}
