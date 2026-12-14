// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {VerifiedCatCollection} from "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert() external;
    function deal(address, uint256) external;
}

contract ContractTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function testConstructorSetsConfig() public {
        VerifiedCatCollection c = new VerifiedCatCollection("Cats", 3);
        require(keccak256(bytes(c.collectionName())) == keccak256(bytes("Cats")), "name");
        require(c.maxSupply() == 3, "maxSupply");
        require(c.mintCounter() == 0, "counter starts at 0");
        require(c.owner() == address(this), "owner is deployer");
        require(c.remaining() == 3, "remaining");
    }

    function testMintIncrementsAndReturnsIds() public {
        VerifiedCatCollection c = new VerifiedCatCollection("Cats", 3);
        require(c.mintOne() == 1, "first id is 1");
        require(c.mintOne() == 2, "second id is 2");
        require(c.mintCounter() == 2, "counter");
        require(c.remaining() == 1, "remaining after two mints");
    }

    function testMintRevertsAtCap() public {
        VerifiedCatCollection c = new VerifiedCatCollection("Cats", 2);
        c.mintOne();
        c.mintOne();
        vm.expectRevert();
        c.mintOne();
    }

    function testZeroMaxSupplyReverts() public {
        vm.expectRevert();
        new VerifiedCatCollection("Cats", 0);
    }
}
