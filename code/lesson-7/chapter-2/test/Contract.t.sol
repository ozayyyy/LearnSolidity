// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {BridgeMint} from "../src/Contract.sol";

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

    function testRelayerMints() public {
        BridgeMint bridge = new BridgeMint(relayer);
        vm.prank(relayer);
        bridge.mint(alice, 100);
        vm.prank(relayer);
        bridge.mint(alice, 50);
        require(bridge.balanceOf(alice) == 150, "minted balance");
        require(bridge.totalMinted() == 150, "total minted");
    }

    function testNonRelayerCannotMint() public {
        BridgeMint bridge = new BridgeMint(relayer);
        vm.expectRevert();
        vm.prank(alice);
        bridge.mint(alice, 100);
        require(bridge.totalMinted() == 0, "nothing minted");
    }

    function testMintRejectsZeroRecipientAndAmount() public {
        BridgeMint bridge = new BridgeMint(relayer);
        vm.expectRevert();
        vm.prank(relayer);
        bridge.mint(address(0), 100);
        vm.expectRevert();
        vm.prank(relayer);
        bridge.mint(alice, 0);
    }

    function testZeroRelayerReverts() public {
        vm.expectRevert();
        new BridgeMint(address(0));
    }
}
