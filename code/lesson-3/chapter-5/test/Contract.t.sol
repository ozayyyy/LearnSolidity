// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MultisigWallet} from "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert() external;
    function deal(address, uint256) external;
}

contract ContractTest {
    Vm internal vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    address internal carol = address(0xCAFE);
    address internal dave = address(0xD00D);
    MultisigWallet internal wallet;

    function setUp() public {
        address[] memory o = new address[](3);
        o[0] = alice; o[1] = bob; o[2] = carol;
        wallet = new MultisigWallet(o, 2);
    }

    function _proposeSelf(bytes memory data) internal returns (uint256 id) {
        vm.prank(alice);
        id = wallet.propose(address(wallet), 0, data);
        vm.prank(alice);
        wallet.confirm(id);
        vm.prank(bob);
        wallet.confirm(id);
    }

    function _executeSelf(bytes memory data) internal {
        uint256 id = _proposeSelf(data);
        vm.prank(alice);
        wallet.execute(id);
    }

    function testAddOwnerViaMultisig() public {
        _executeSelf(abi.encodeWithSignature("addOwner(address)", dave));
        require(wallet.isOwner(dave) && wallet.ownerCount() == 4, "added");
    }

    function testDirectAddOwnerReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        wallet.addOwner(dave);
    }

    function testRemoveOwnerViaMultisig() public {
        _executeSelf(abi.encodeWithSignature("removeOwner(address)", carol));
        require(!wallet.isOwner(carol) && wallet.ownerCount() == 2, "removed");
        require(wallet.isOwner(alice) && wallet.isOwner(bob), "others remain");
    }

    function testChangeThresholdBounds() public {
        _executeSelf(abi.encodeWithSignature("changeThreshold(uint256)", 3));
        require(wallet.threshold() == 3, "raised");
        uint256 id = _proposeSelf(abi.encodeWithSignature("changeThreshold(uint256)", 4));
        vm.prank(alice);
        vm.expectRevert();
        wallet.execute(id);
    }

    function testRemoveBreakingThresholdReverts() public {
        _executeSelf(abi.encodeWithSignature("changeThreshold(uint256)", 3));
        uint256 id = _proposeSelf(abi.encodeWithSignature("removeOwner(address)", carol));
        vm.prank(alice);
        vm.expectRevert();
        wallet.execute(id);
        require(wallet.isOwner(carol), "still owner");
    }
}
