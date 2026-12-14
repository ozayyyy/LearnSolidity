// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface Vm {
    function prank(address sender) external;
    function startPrank(address sender) external;
    function stopPrank() external;
    function warp(uint256 timestamp) external;
    function expectRevert() external;
    function deal(address account, uint256 amount) external;
}

Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

import {SimpleLending} from "../src/Contract.sol";

contract ContractTest {
    SimpleLending internal lending;
    address internal alice = address(0xA11CE); // the liquidator

    function setUp() public {
        lending = new SimpleLending(2000e18);
        lending.deposit(10e18);
    }

    function _makeUnhealthy() internal {
        lending.borrow(15_000e18); // max debt at price 2000
        lending.setPrice(1750e18); // value 17,500; health factor ~0.933
        require(lending.getHealthFactor(address(this)) < 1e18, "unhealthy");
    }

    function testLiquidationSeizesWithBonus() public {
        _makeUnhealthy();
        vm.prank(alice);
        lending.liquidate(address(this), 7_500e18); // 50% close factor
        require(lending.debt(address(this)) == 7_500e18, "debt halved");
        // Seized: 7,500 * 105% / 1750 = 4.5 collateral units.
        require(lending.collateral(alice) == 4.5e18, "liquidator seized");
        require(lending.collateral(address(this)) == 5.5e18, "borrower left");
        require(lending.getHealthFactor(address(this)) >= 1e18, "healthy again");
    }

    function testHealthyPositionCannotBeLiquidated() public {
        lending.borrow(10_000e18); // health factor 1.6
        vm.startPrank(alice);
        vm.expectRevert();
        lending.liquidate(address(this), 1_000e18);
        vm.stopPrank();
    }

    function testCloseFactorLimit() public {
        _makeUnhealthy();
        vm.startPrank(alice);
        vm.expectRevert();
        lending.liquidate(address(this), 7_501e18); // over 50% of 15,000
        vm.stopPrank();
    }

    function testSelfLiquidationReverts() public {
        _makeUnhealthy();
        vm.expectRevert();
        lending.liquidate(address(this), 1_000e18);
    }
}
