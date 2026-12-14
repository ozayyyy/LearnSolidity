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
        lending.deposit(10e18); // value 20,000
    }

    function testHealthFactorWithDebt() public {
        lending.borrow(10_000e18);
        // 20,000 * 80% / 10,000 = 1.6
        require(lending.getHealthFactor(address(this)) == 1.6e18, "health factor");
        require(lending.isHealthy(address(this)), "healthy");
    }

    function testNoDebtMeansMaxHealth() public {
        require(lending.getHealthFactor(address(this)) == type(uint256).max, "max health");
        require(lending.isHealthy(address(this)), "healthy");
    }

    function testPriceDropMakesUnhealthy() public {
        lending.borrow(10_000e18);
        lending.setPrice(1250e18); // value 12,500; 12,500*80%/10,000 = 1.0
        require(lending.getHealthFactor(address(this)) == 1e18, "at the edge");
        require(lending.isHealthy(address(this)), "edge is still healthy");
        lending.setPrice(1000e18); // value 10,000 -> health factor 0.8
        require(lending.getHealthFactor(address(this)) == 0.8e18, "below water");
        require(!lending.isHealthy(address(this)), "unhealthy");
    }

    function testInterestLowersHealthFactor() public {
        lending.borrow(10_000e18);
        vm.warp(block.timestamp + 365 days); // debt grows, price unchanged
        uint256 hf = lending.getHealthFactor(address(this));
        require(hf < 1.6e18 && hf > 1.4e18, "interest eroded health");
    }
}
