// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CounterLogic, SimpleProxy} from "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert() external;
    function deal(address, uint256) external;
}

contract ContractTest {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    address internal relayer = address(0x8E1A7E5);

    function testIncrementThroughProxyUsesProxyStorage() public {
        CounterLogic logic = new CounterLogic();
        SimpleProxy proxy = new SimpleProxy(address(logic));
        CounterLogic viaProxy = CounterLogic(address(proxy));
        viaProxy.increment();
        viaProxy.increment();
        require(viaProxy.count() == 2, "count in proxy storage");
        require(logic.count() == 0, "logic storage untouched");
    }

    function testTwoProxiesHaveSeparateState() public {
        CounterLogic logic = new CounterLogic();
        SimpleProxy proxyA = new SimpleProxy(address(logic));
        SimpleProxy proxyB = new SimpleProxy(address(logic));
        CounterLogic(address(proxyA)).increment();
        require(CounterLogic(address(proxyA)).count() == 1, "proxy A count");
        require(CounterLogic(address(proxyB)).count() == 0, "proxy B count");
    }

    function testZeroImplementationReverts() public {
        vm.expectRevert();
        new SimpleProxy(address(0));
    }
}
