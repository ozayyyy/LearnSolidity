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
        vm.deal(alice, 10000);
        vm.deal(bob, 10000);
        vm.deal(carol, 10000);
    }

    function testFirstAndSecondMint() public {
        vm.prank(alice);
        require(amm.addLiquidity{value: 1000}(1000) == 1000, "first shares");
        vm.prank(bob);
        require(amm.addLiquidity{value: 500}(500) == 500, "second shares");
        require(amm.totalShares() == 1500, "total");
        require(amm.shares(alice) == 1000 && amm.shares(bob) == 500, "balances");
    }

    function testImbalancedMintUsesSmallerSide() public {
        vm.prank(alice);
        amm.addLiquidity{value: 1000}(1000);
        vm.prank(carol);
        require(amm.addLiquidity{value: 500}(100) == 100, "token side limits");
    }

    function testRemoveLiquidityProportional() public {
        vm.prank(alice);
        amm.addLiquidity{value: 1000}(1000);
        vm.prank(bob);
        amm.addLiquidity{value: 500}(500);
        vm.prank(alice);
        (uint256 ethOut, uint256 tokenOut) = amm.removeLiquidity(500);
        require(ethOut == 500 && tokenOut == 500, "proportional out");
        require(alice.balance == 9500, "ETH returned");
        require(amm.tokenBalance(alice) == 500, "tokens credited");
        require(amm.shares(alice) == 500 && amm.totalShares() == 1000, "burned");
        (uint256 e, uint256 t) = amm.getReserves();
        require(e == 1000 && t == 1000, "reserves shrank");
    }

    function testRemoveTooManySharesReverts() public {
        vm.prank(alice);
        amm.addLiquidity{value: 1000}(1000);
        vm.prank(alice);
        vm.expectRevert();
        amm.removeLiquidity(1001);
    }

    function testZeroDepositReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        amm.addLiquidity{value: 0}(100);
    }
}
