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

    function testApproveSetsAllowance() public {
        LessonToken t = new LessonToken(1000);
        require(t.approve(alice, 250), "returns true");
        require(t.allowance(address(this), alice) == 250, "allowance set");
        require(t.allowance(alice, address(this)) == 0, "reverse direction is separate");
        require(t.balanceOf(address(this)) == 1000, "no tokens moved");
    }

    function testApproveOverwritesAndRevokes() public {
        LessonToken t = new LessonToken(1000);
        t.approve(alice, 250);
        t.approve(alice, 50);
        require(t.allowance(address(this), alice) == 50, "overwritten, not added");
        t.approve(alice, 0);
        require(t.allowance(address(this), alice) == 0, "revoked");
    }

    function testApproveIsPerSpender() public {
        LessonToken t = new LessonToken(1000);
        t.approve(alice, 10);
        t.approve(bob, 20);
        require(t.allowance(address(this), alice) == 10, "alice allowance");
        require(t.allowance(address(this), bob) == 20, "bob allowance");
    }

    function testApproveZeroSpenderReverts() public {
        LessonToken t = new LessonToken(1000);
        vm.expectRevert();
        t.approve(address(0), 10);
    }
}
