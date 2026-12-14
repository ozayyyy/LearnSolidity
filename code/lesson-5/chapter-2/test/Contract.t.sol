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
        lending = new SimpleLending(2000e18);
        lending.deposit(10e18); // value 20,000; max debt 15,000
    }

    function testBorrowUpToMaxLtv() public {
        lending.borrow(15_000e18);
        require(lending.debt(address(this)) == 15_000e18, "debt at cap");
    }

    function testBorrowAboveMaxReverts() public {
        lending.borrow(15_000e18);
        vm.expectRevert();
        lending.borrow(1); // one wei past the cap
    }

    function testRepayReducesDebt() public {
        lending.borrow(10_000e18);
        lending.repay(4_000e18);
        require(lending.debt(address(this)) == 6_000e18, "debt after repay");
        vm.expectRevert();
        lending.repay(6_001e18);
    }

    function testWithdrawKeepsPositionSafe() public {
        lending.borrow(15_000e18);
        vm.expectRevert();
        lending.withdraw(1e18); // remaining value 18,000 x 80% < debt
        lending.withdraw(0.5e18); // remaining value 19,000 x 80% >= debt
        require(lending.collateral(address(this)) == 9.5e18, "collateral");
    }

    function testBorrowWithoutCollateralReverts() public {
        vm.startPrank(alice);
        vm.expectRevert();
        lending.borrow(1e18);
        vm.stopPrank();
    }
}
