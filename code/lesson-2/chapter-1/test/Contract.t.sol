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

    function testMetadata() public {
        LessonToken t = new LessonToken(1000);
        require(keccak256(bytes(t.name())) == keccak256(bytes("Lesson Token")), "name");
        require(keccak256(bytes(t.symbol())) == keccak256(bytes("LESSON")), "symbol");
        require(t.decimals() == 18, "decimals");
    }

    function testInitialSupplyCreditedToDeployer() public {
        LessonToken t = new LessonToken(1000);
        require(t.totalSupply() == 1000, "totalSupply");
        require(t.balanceOf(address(this)) == 1000, "deployer balance");
    }

    function testOtherBalancesStartAtZero() public {
        LessonToken t = new LessonToken(1000);
        require(t.balanceOf(alice) == 0, "alice starts empty");
        LessonToken empty = new LessonToken(0);
        require(empty.totalSupply() == 0, "zero supply allowed");
        require(empty.balanceOf(address(this)) == 0, "zero balance");
    }
}
