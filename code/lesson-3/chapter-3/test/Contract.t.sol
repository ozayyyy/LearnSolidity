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

    function _propose() internal returns (uint256) {
        vm.prank(alice);
        return wallet.propose(dave, 1 ether, "");
    }

    function testConfirmationsAccumulate() public {
        uint256 id = _propose();
        vm.prank(alice);
        wallet.confirm(id);
        vm.prank(bob);
        wallet.confirm(id);
        (, , , , uint256 confs) = wallet.getProposal(id);
        require(confs == 2, "count");
        require(wallet.hasConfirmed(id, alice) && wallet.hasConfirmed(id, bob), "flags");
        require(!wallet.hasConfirmed(id, carol), "carol not confirmed");
    }

    function testDoubleConfirmReverts() public {
        uint256 id = _propose();
        vm.prank(alice);
        wallet.confirm(id);
        vm.prank(alice);
        vm.expectRevert();
        wallet.confirm(id);
    }

    function testNonOwnerCannotConfirm() public {
        uint256 id = _propose();
        vm.prank(dave);
        vm.expectRevert();
        wallet.confirm(id);
    }

    function testUnknownProposalReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        wallet.confirm(99);
    }
}
