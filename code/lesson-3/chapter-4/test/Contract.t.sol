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

    uint256 internal pid;

    function _setupProposal() internal {
        vm.deal(address(wallet), 5 ether);
        vm.prank(alice);
        pid = wallet.propose(dave, 1 ether, "");
    }

    function _confirmBoth() internal {
        vm.prank(alice);
        wallet.confirm(pid);
        vm.prank(bob);
        wallet.confirm(pid);
    }

    function testExecuteTransfersEth() public {
        _setupProposal();
        _confirmBoth();
        vm.prank(alice);
        wallet.execute(pid);
        require(dave.balance == 1 ether, "paid");
        require(address(wallet).balance == 4 ether, "wallet balance");
        (, , , bool executed, ) = wallet.getProposal(pid);
        require(executed, "marked executed");
    }

    function testExecuteBeforeThresholdReverts() public {
        _setupProposal();
        vm.prank(alice);
        wallet.confirm(pid);
        vm.prank(alice);
        vm.expectRevert();
        wallet.execute(pid);
    }

    function testDoubleExecuteReverts() public {
        _setupProposal();
        _confirmBoth();
        vm.prank(alice);
        wallet.execute(pid);
        vm.prank(bob);
        vm.expectRevert();
        wallet.execute(pid);
    }

    function testNonOwnerCannotExecute() public {
        _setupProposal();
        _confirmBoth();
        vm.prank(dave);
        vm.expectRevert();
        wallet.execute(pid);
    }
}
