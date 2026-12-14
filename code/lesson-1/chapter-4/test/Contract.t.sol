// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MintLog} from "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert() external;
    function deal(address, uint256) external;
    function expectEmit(bool, bool, bool, bool) external;
}

contract ContractTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address alice = address(0xA11CE);

    event Minted(address indexed minter, uint256 indexed tokenId);
    event VerificationChanged(address indexed account, bool verified);

    function testMintEmitsAndCounts() public {
        MintLog log = new MintLog();
        vm.expectEmit(true, true, false, false);
        emit Minted(alice, 1);
        vm.prank(alice);
        require(log.mint() == 1, "first id");
        require(log.mintCounter() == 1, "counter");
    }

    function testSetVerifiedEmitsAndStores() public {
        MintLog log = new MintLog();
        vm.expectEmit(true, false, false, true);
        emit VerificationChanged(alice, true);
        log.setVerified(alice, true);
        require(log.isVerified(alice), "stored flag");
    }

    function testNonOwnerCannotSetVerified() public {
        MintLog log = new MintLog();
        vm.prank(alice);
        vm.expectRevert();
        log.setVerified(alice, true);
        require(!log.isVerified(alice), "flag unchanged");
    }
}
