// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CounterLogic, CounterLogicV2, SlotProxy} from "../src/Contract.sol";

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

    function testImplementationReadFromSlot() public {
        CounterLogic logic = new CounterLogic();
        SlotProxy proxy = new SlotProxy(address(logic));
        require(proxy.implementation() == address(logic), "slot holds logic");
        require(proxy.admin() == address(this), "deployer is admin");
    }

    function testAdminUpgradesAndStateSurvives() public {
        CounterLogic logic = new CounterLogic();
        CounterLogicV2 logicV2 = new CounterLogicV2();
        SlotProxy proxy = new SlotProxy(address(logic));
        CounterLogic(address(proxy)).increment();
        proxy.setImplementation(address(logicV2));
        require(proxy.implementation() == address(logicV2), "upgraded");
        CounterLogic(address(proxy)).increment();
        require(CounterLogic(address(proxy)).count() == 3, "v2 adds two, state kept");
    }

    function testNonAdminCannotUpgrade() public {
        CounterLogic logic = new CounterLogic();
        SlotProxy proxy = new SlotProxy(address(logic));
        vm.expectRevert();
        vm.prank(alice);
        proxy.setImplementation(address(0xBEEF));
        require(proxy.implementation() == address(logic), "unchanged");
    }

    function testZeroImplementationReverts() public {
        CounterLogic logic = new CounterLogic();
        SlotProxy proxy = new SlotProxy(address(logic));
        vm.expectRevert();
        proxy.setImplementation(address(0));
    }
}
