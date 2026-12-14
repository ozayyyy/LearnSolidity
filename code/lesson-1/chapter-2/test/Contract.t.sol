// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {RegistryBook} from "../src/Contract.sol";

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

    function testAddAndGetEntries() public {
        RegistryBook r = new RegistryBook();
        require(r.addEntry(alice, "alice", 10) == 0, "first id");
        require(r.addEntry(bob, "bob", 20) == 1, "second id");
        require(r.entryCount() == 2, "count");
        (address account, string memory label, uint256 score, bool active) = r.getEntry(1);
        require(account == bob, "account");
        require(keccak256(bytes(label)) == keccak256(bytes("bob")), "label");
        require(score == 20, "score");
        require(active, "starts active");
    }

    function testDeactivate() public {
        RegistryBook r = new RegistryBook();
        r.addEntry(alice, "alice", 10);
        r.deactivate(0);
        (,,, bool active) = r.getEntry(0);
        require(!active, "deactivated");
        require(r.entryCount() == 1, "entry is kept, not removed");
    }

    function testOutOfRangeReverts() public {
        RegistryBook r = new RegistryBook();
        vm.expectRevert();
        r.getEntry(0);
        r.addEntry(alice, "alice", 10);
        vm.expectRevert();
        r.deactivate(1);
    }

    function testZeroAccountReverts() public {
        RegistryBook r = new RegistryBook();
        vm.expectRevert();
        r.addEntry(address(0), "nobody", 1);
    }
}
