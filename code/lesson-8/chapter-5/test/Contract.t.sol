// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {VaultV1, VaultV2, MiniProxy} from "../src/Contract.sol";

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

    function testUpgradePreservesBalances() public {
        VaultV1 v1 = new VaultV1();
        MiniProxy proxy = new MiniProxy(address(v1));
        VaultV1 vault = VaultV1(address(proxy));
        vm.deal(alice, 10 ether);
        vm.prank(alice);
        vault.deposit{value: 3 ether}();
        VaultV2 v2 = new VaultV2();
        proxy.upgradeTo(address(v2));
        VaultV2 vaultV2 = VaultV2(address(proxy));
        require(vaultV2.balances(alice) == 3 ether, "balance survived upgrade");
        require(vaultV2.totalDeposits() == 3 ether, "total survived upgrade");
        require(address(proxy).balance == 3 ether, "ETH still in proxy");
    }

    function testNewFeatureWorksOnOldState() public {
        VaultV1 v1 = new VaultV1();
        MiniProxy proxy = new MiniProxy(address(v1));
        vm.deal(alice, 10 ether);
        vm.prank(alice);
        VaultV1(address(proxy)).deposit{value: 3 ether}();
        proxy.upgradeTo(address(new VaultV2()));
        VaultV2 vaultV2 = VaultV2(address(proxy));
        vm.prank(alice);
        vaultV2.claimBonus();
        require(vaultV2.bonusPoints(alice) == 3 ether, "bonus from old balance");
        require(vaultV2.totalBonus() == 3 ether, "total bonus");
        vm.expectRevert();
        vm.prank(alice);
        vaultV2.claimBonus();
    }

    function testDepositStillWorksAfterUpgrade() public {
        VaultV1 v1 = new VaultV1();
        MiniProxy proxy = new MiniProxy(address(v1));
        vm.deal(alice, 10 ether);
        vm.prank(alice);
        VaultV1(address(proxy)).deposit{value: 1 ether}();
        proxy.upgradeTo(address(new VaultV2()));
        VaultV2 vaultV2 = VaultV2(address(proxy));
        vm.prank(alice);
        vaultV2.deposit{value: 2 ether}();
        require(vaultV2.balances(alice) == 3 ether, "deposits accumulate");
        require(vaultV2.totalDeposits() == 3 ether, "total accumulates");
    }

    function testClaimBonusWithoutBalanceReverts() public {
        VaultV2 v2 = new VaultV2();
        MiniProxy proxy = new MiniProxy(address(v2));
        vm.expectRevert();
        vm.prank(alice);
        VaultV2(address(proxy)).claimBonus();
    }
}
