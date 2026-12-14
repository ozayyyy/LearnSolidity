// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {SimpleAMM} from "../src/Contract.sol";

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
    address internal trader = address(0x7A11);
    SimpleAMM internal amm;

    function setUp() public {
        amm = new SimpleAMM();
        vm.deal(alice, 20000);
        vm.prank(alice);
        amm.addLiquidity{value: 10000}(10000);
        vm.deal(trader, 1000);
        vm.warp(1000);
    }

    function testSwapWithinSlippageAndDeadline() public {
        vm.prank(trader);
        uint256 out = amm.swapEthForToken{value: 1000}(906, 1000);
        require(out == 906, "executed at minOut, on deadline");
    }

    function testSlippageReverts() public {
        vm.prank(trader);
        vm.expectRevert();
        amm.swapEthForToken{value: 1000}(907, 2000);
        (uint256 e, uint256 t) = amm.getReserves();
        require(e == 10000 && t == 10000, "state unchanged");
        require(trader.balance == 1000, "ETH kept");
    }

    function testExpiredDeadlineReverts() public {
        vm.prank(trader);
        vm.expectRevert();
        amm.swapEthForToken{value: 1000}(0, 999);
    }

    function testTokenSwapProtection() public {
        vm.prank(trader);
        amm.swapEthForToken{value: 1000}(906, 2000);
        vm.prank(trader);
        vm.expectRevert();
        amm.swapTokenForEth(906, 994, 2000);
        vm.prank(trader);
        require(amm.swapTokenForEth(906, 993, 2000) == 993, "at minOut works");
    }
}
