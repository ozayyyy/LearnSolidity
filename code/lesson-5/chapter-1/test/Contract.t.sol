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
    address internal alice = address(0xA11CE);

    function setUp() public {
        lending = new SimpleLending(2000e18); // 1 collateral unit = 2000
    }

    function testDepositAndWithdraw() public {
        lending.deposit(10e18);
        require(lending.collateral(address(this)) == 10e18, "collateral");
        require(lending.collateralValue(address(this)) == 20_000e18, "value");
        lending.withdraw(4e18);
        require(lending.collateral(address(this)) == 6e18, "after withdraw");
    }

    function testWithdrawTooMuchReverts() public {
        lending.deposit(1e18);
        vm.expectRevert();
        lending.withdraw(2e18);
    }

    function testZeroDepositReverts() public {
        vm.expectRevert();
        lending.deposit(0);
    }

    function testOnlyAdminSetsPrice() public {
        vm.startPrank(alice);
        vm.expectRevert();
        lending.setPrice(1e18);
        vm.stopPrank();
        lending.setPrice(2500e18);
        require(lending.price() == 2500e18, "price updated");
    }
}
