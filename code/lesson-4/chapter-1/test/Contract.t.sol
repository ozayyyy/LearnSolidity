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
    }

    function testAddLiquidity() public {
        vm.prank(alice);
        amm.addLiquidity{value: 1000}(4000);
        (uint256 e, uint256 t) = amm.getReserves();
        require(e == 1000 && t == 4000, "reserves");
        require(address(amm).balance == 1000, "ETH held");
    }

    function testDepositsAccumulate() public {
        vm.prank(alice);
        amm.addLiquidity{value: 1000}(4000);
        vm.prank(alice);
        amm.addLiquidity{value: 500}(2000);
        (uint256 e, uint256 t) = amm.getReserves();
        require(e == 1500 && t == 6000, "reserves");
    }

    function testZeroEthReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        amm.addLiquidity{value: 0}(100);
    }

    function testZeroTokenReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        amm.addLiquidity{value: 100}(0);
    }
}
