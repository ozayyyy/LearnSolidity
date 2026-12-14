// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {RateLimitedBridge} from "../src/Contract.sol";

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

    function testMintWithinCap() public {
        RateLimitedBridge bridge = new RateLimitedBridge(relayer, 100);
        vm.prank(relayer);
        bridge.mint(alice, 60);
        vm.prank(relayer);
        bridge.mint(bob, 40);
        require(bridge.mintedInWindow() == 100, "window total");
        require(bridge.totalMinted() == 100, "total minted");
    }

    function testMintAboveCapReverts() public {
        RateLimitedBridge bridge = new RateLimitedBridge(relayer, 100);
        vm.prank(relayer);
        bridge.mint(alice, 60);
        vm.expectRevert();
        vm.prank(relayer);
        bridge.mint(alice, 41);
        require(bridge.balances(alice) == 60, "over-cap mint rejected");
    }

    function testWindowResetsAfterPeriod() public {
        RateLimitedBridge bridge = new RateLimitedBridge(relayer, 100);
        vm.prank(relayer);
        bridge.mint(alice, 100);
        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(relayer);
        bridge.mint(alice, 100);
        require(bridge.balances(alice) == 200, "new window allows minting");
        require(bridge.mintedInWindow() == 100, "counter restarted");
    }

    function testPauseBlocksAndUnpauseRestores() public {
        RateLimitedBridge bridge = new RateLimitedBridge(relayer, 100);
        bridge.pause();
        require(bridge.paused(), "paused flag");
        vm.expectRevert();
        vm.prank(relayer);
        bridge.mint(alice, 10);
        bridge.unpause();
        vm.prank(relayer);
        bridge.mint(alice, 10);
        require(bridge.balances(alice) == 10, "minting restored");
    }

    function testOnlyOwnerPausesAndSetsCap() public {
        RateLimitedBridge bridge = new RateLimitedBridge(relayer, 100);
        vm.expectRevert();
        vm.prank(alice);
        bridge.pause();
        vm.expectRevert();
        vm.prank(relayer);
        bridge.setPeriodCap(1000000);
        bridge.setPeriodCap(500);
        require(bridge.periodCap() == 500, "owner updated cap");
    }
}
