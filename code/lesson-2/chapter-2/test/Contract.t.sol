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

    function testTransferMovesBalances() public {
        LessonToken t = new LessonToken(1000);
        require(t.transfer(alice, 300), "returns true");
        require(t.balanceOf(address(this)) == 700, "sender debited");
        require(t.balanceOf(alice) == 300, "recipient credited");
        require(t.totalSupply() == 1000, "supply unchanged");
    }

    function testTransferFromHolder() public {
        LessonToken t = new LessonToken(1000);
        t.transfer(alice, 300);
        vm.prank(alice);
        require(t.transfer(bob, 120), "alice sends on");
        require(t.balanceOf(alice) == 180, "alice balance");
        require(t.balanceOf(bob) == 120, "bob balance");
    }

    function testInsufficientBalanceReverts() public {
        LessonToken t = new LessonToken(100);
        vm.expectRevert();
        t.transfer(alice, 101);
        vm.prank(alice);
        vm.expectRevert();
        t.transfer(bob, 1);
    }

    function testTransferToZeroReverts() public {
        LessonToken t = new LessonToken(100);
        vm.expectRevert();
        t.transfer(address(0), 10);
        require(t.balanceOf(address(this)) == 100, "balance untouched");
    }
}
