// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CounterLogic, CounterLogicV2, AdminProxy} from "../src/Contract.sol";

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

    function testUserCallsLogicAdminUpgrades() public {
        CounterLogic logic = new CounterLogic();
        CounterLogicV2 logicV2 = new CounterLogicV2();
        AdminProxy proxy = new AdminProxy(address(logic));
        vm.prank(alice);
        CounterLogic(address(proxy)).increment();
        proxy.upgradeTo(address(logicV2));
        require(proxy.implementation() == address(logicV2), "upgraded by admin");
        vm.prank(alice);
        CounterLogic(address(proxy)).increment();
        vm.prank(alice);
        require(CounterLogic(address(proxy)).count() == 3, "state kept, v2 logic");
    }

    function testNonAdminCannotUpgrade() public {
        CounterLogic logic = new CounterLogic();
        AdminProxy proxy = new AdminProxy(address(logic));
        vm.expectRevert();
        vm.prank(alice);
        proxy.upgradeTo(address(0xBEEF));
        require(proxy.implementation() == address(logic), "unchanged");
    }

    function testAdminCannotCallLogic() public {
        CounterLogic logic = new CounterLogic();
        AdminProxy proxy = new AdminProxy(address(logic));
        // The test contract deployed the proxy, so it is the admin.
        vm.expectRevert();
        CounterLogic(address(proxy)).increment();
        vm.prank(alice);
        CounterLogic(address(proxy)).increment();
        vm.prank(alice);
        require(CounterLogic(address(proxy)).count() == 1, "user call forwarded");
    }

    function testZeroUpgradeReverts() public {
        CounterLogic logic = new CounterLogic();
        AdminProxy proxy = new AdminProxy(address(logic));
        vm.expectRevert();
        proxy.upgradeTo(address(0));
    }
}
