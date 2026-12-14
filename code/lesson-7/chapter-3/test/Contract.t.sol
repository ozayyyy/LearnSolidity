// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MessageInbox} from "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert() external;
    function deal(address, uint256) external;
}

contract ContractTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    address internal relayer = address(0x8E1A7E5);

    bytes32 internal msg1 = keccak256("message-1");
    bytes32 internal msg2 = keccak256("message-2");

    function testProcessMessageMintsOnce() public {
        MessageInbox inbox = new MessageInbox(relayer);
        vm.prank(relayer);
        inbox.processMessage(msg1, alice, 100);
        require(inbox.balances(alice) == 100, "minted");
        require(inbox.isProcessed(msg1), "marked processed");
        require(inbox.totalMinted() == 100, "total");
    }

    function testReplayReverts() public {
        MessageInbox inbox = new MessageInbox(relayer);
        vm.prank(relayer);
        inbox.processMessage(msg1, alice, 100);
        vm.expectRevert();
        vm.prank(relayer);
        inbox.processMessage(msg1, alice, 100);
        require(inbox.balances(alice) == 100, "no double mint");
    }

    function testDifferentMessageIdSucceeds() public {
        MessageInbox inbox = new MessageInbox(relayer);
        vm.prank(relayer);
        inbox.processMessage(msg1, alice, 100);
        vm.prank(relayer);
        inbox.processMessage(msg2, alice, 100);
        require(inbox.balances(alice) == 200, "both messages minted");
    }

    function testNonRelayerCannotProcessOrConsume() public {
        MessageInbox inbox = new MessageInbox(relayer);
        vm.expectRevert();
        vm.prank(alice);
        inbox.processMessage(msg1, alice, 100);
        require(!inbox.isProcessed(msg1), "id not consumed");
        vm.prank(relayer);
        inbox.processMessage(msg1, alice, 100);
        require(inbox.balances(alice) == 100, "relayer still can process");
    }
}
