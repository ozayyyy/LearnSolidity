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
    }

    function testQuote() public view {
        require(amm.getAmountOut(1000, 10000, 10000) == 909, "formula");
        require(amm.quoteEthForToken(1000) == 909, "eth quote");
        require(amm.quoteTokenForEth(1000) == 909, "token quote");
    }

    function testPriceImpact() public view {
        // Doubling the input less than doubles the output; a trade as
        // large as the whole reserve only buys half the other side.
        require(amm.getAmountOut(2000, 10000, 10000) == 1666, "impact");
        require(amm.getAmountOut(10000, 10000, 10000) == 5000, "half pool");
    }

    function testZeroInputReverts() public {
        vm.expectRevert();
        amm.getAmountOut(0, 10000, 10000);
    }

    function testZeroReserveReverts() public {
        vm.expectRevert();
        amm.getAmountOut(100, 0, 10000);
    }
}
