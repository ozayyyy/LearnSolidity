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
    }

    function testSwapEthForTokenWithFee() public {
        vm.prank(trader);
        uint256 out = amm.swapEthForToken{value: 1000}();
        require(out == 906, "906 after 0.3% fee, not 909");
        require(amm.tokenBalance(trader) == 906, "credited");
        (uint256 e, uint256 t) = amm.getReserves();
        require(e == 11000 && t == 9094, "reserves");
    }

    function testSwapTokenBackForEth() public {
        vm.prank(trader);
        amm.swapEthForToken{value: 1000}();
        vm.prank(trader);
        uint256 ethOut = amm.swapTokenForEth(906);
        require(ethOut == 993, "fee and impact both ways");
        require(trader.balance == 993, "ETH received");
        require(amm.tokenBalance(trader) == 0, "tokens spent");
        (uint256 e, uint256 t) = amm.getReserves();
        require(e == 10007 && t == 10000, "pool kept the fees");
    }

    function testZeroSwapReverts() public {
        vm.prank(trader);
        vm.expectRevert();
        amm.swapEthForToken{value: 0}();
    }

    function testSwapMoreTokensThanOwnedReverts() public {
        vm.prank(trader);
        vm.expectRevert();
        amm.swapTokenForEth(1);
    }
}
