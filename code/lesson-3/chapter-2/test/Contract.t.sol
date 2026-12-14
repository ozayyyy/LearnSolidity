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

    function testOwnerProposes() public {
        vm.prank(alice);
        uint256 id = wallet.propose(dave, 1 ether, "");
        require(id == 0 && wallet.proposalCount() == 1, "id/count");
        (address to, uint256 value, , bool executed, uint256 confs) = wallet.getProposal(id);
        require(to == dave && value == 1 ether && !executed && confs == 0, "fields");
    }

    function testIdsIncrement() public {
        vm.prank(alice);
        require(wallet.propose(dave, 1, "") == 0, "first id");
        vm.prank(bob);
        require(wallet.propose(carol, 2, "") == 1, "second id");
        require(wallet.proposalCount() == 2, "count");
    }

    function testNonOwnerCannotPropose() public {
        vm.prank(dave);
        vm.expectRevert();
        wallet.propose(dave, 1, "");
    }

    function testZeroTargetReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        wallet.propose(address(0), 1, "");
    }
}
