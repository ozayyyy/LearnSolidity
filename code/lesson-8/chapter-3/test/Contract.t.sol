// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {InitializableVault, MiniProxy} from "../src/Contract.sol";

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

    function deployVault() internal returns (InitializableVault logic, MiniProxy proxy, InitializableVault vault) {
        logic = new InitializableVault();
        proxy = new MiniProxy(address(logic));
        vault = InitializableVault(address(proxy));
    }

    function testInitializeThroughProxy() public {
        (InitializableVault logic, , InitializableVault vault) = deployVault();
        vault.initialize(alice);
        require(vault.owner() == alice, "owner set in proxy storage");
        require(vault.initialized(), "flag set");
        require(logic.owner() == address(0), "logic storage untouched");
        require(!logic.initialized(), "logic itself uninitialized");
    }

    function testReinitializeReverts() public {
        (, , InitializableVault vault) = deployVault();
        vault.initialize(alice);
        vm.expectRevert();
        vm.prank(bob);
        vault.initialize(bob);
        require(vault.owner() == alice, "owner unchanged");
    }

    function testDepositAndWithdraw() public {
        (, MiniProxy proxy, InitializableVault vault) = deployVault();
        vault.initialize(alice);
        vm.deal(bob, 5 ether);
        vm.prank(bob);
        vault.deposit{value: 2 ether}();
        require(vault.totalDeposits() == 2 ether, "deposit tracked");
        require(address(proxy).balance == 2 ether, "ETH held by proxy");
        uint256 before = alice.balance;
        vm.prank(alice);
        vault.withdraw(2 ether);
        require(alice.balance == before + 2 ether, "owner withdrew");
    }

    function testDepositBeforeInitializeReverts() public {
        (, , InitializableVault vault) = deployVault();
        vm.deal(bob, 5 ether);
        vm.expectRevert();
        vm.prank(bob);
        vault.deposit{value: 1 ether}();
    }
}
