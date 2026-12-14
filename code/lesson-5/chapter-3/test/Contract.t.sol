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

    function setUp() public {
        lending = new SimpleLending(2000e18);
        lending.deposit(10e18);
    }

    function testInterestAccruesOverYear() public {
        lending.borrow(1_000e18);
        vm.warp(block.timestamp + 365 days);
        // 1000 * 3e9 * 31,536,000 / 1e18 = 94.608 of interest.
        require(lending.currentDebt(address(this)) == 1_094_608e15, "current debt");
        require(lending.debt(address(this)) == 1_000e18, "not yet materialised");
        lending.accrueInterest(address(this));
        require(lending.debt(address(this)) == 1_094_608e15, "materialised");
        lending.accrueInterest(address(this)); // same timestamp: no double charge
        require(lending.debt(address(this)) == 1_094_608e15, "no double accrual");
    }

    function testNoInterestWithoutDebt() public {
        vm.warp(block.timestamp + 365 days);
        require(lending.currentDebt(address(this)) == 0, "zero debt stays zero");
    }

    function testRepayAfterAccrual() public {
        lending.borrow(1_000e18);
        vm.warp(block.timestamp + 365 days);
        lending.repay(1_094_608e15); // principal plus a year of interest
        require(lending.debt(address(this)) == 0, "fully repaid");
    }

    function testInterestTightensBorrowLimit() public {
        lending.borrow(15_000e18); // at the cap
        vm.warp(block.timestamp + 365 days); // debt grows past the cap
        vm.expectRevert();
        lending.borrow(1);
    }
}
