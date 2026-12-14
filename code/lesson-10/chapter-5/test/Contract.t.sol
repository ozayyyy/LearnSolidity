// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "../src/Contract.sol";

interface Vm {
    function prank(address) external;
    function warp(uint256) external;
    function roll(uint256) external;
    function deal(address, uint256) external;
    function expectRevert() external;
    function sign(uint256, bytes32) external returns (uint8, bytes32, bytes32);
    function addr(uint256) external returns (address);
}

contract Attacker {
    SafeVault internal vault;
    uint256 public reentryAttempts;

    constructor(SafeVault vault_) {
        vault = vault_;
    }

    function attack() external payable {
        vault.deposit{value: msg.value}();
        vault.withdraw(msg.value);
    }

    receive() external payable {
        if (reentryAttempts == 0) {
            reentryAttempts++;
            (bool ok, ) = address(vault).call(
                abi.encodeWithSignature("withdraw(uint256)", 1 ether)
            );
            ok; // expected to fail; ignore and keep the first withdrawal
        }
    }
}

contract ContractTest {
    Vm internal vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    SafeVault internal vault;
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);

    function setUp() public {
        vault = new SafeVault();
        vm.deal(address(this), 100 ether);
        vm.deal(alice, 100 ether);
        vm.deal(bob, 100 ether);
    }

    receive() external payable {}

    function _assertInvariant() internal view {
        require(address(vault).balance >= vault.totalLiabilities(), "solvent");
    }

    function testDepositAndWithdraw() public {
        vm.prank(alice);
        vault.deposit{value: 5 ether}();
        uint256 before = alice.balance;
        vm.prank(alice);
        vault.withdraw(2 ether);
        require(alice.balance == before + 2 ether, "paid out");
        require(vault.balances(alice) == 3 ether, "balance reduced");
        _assertInvariant();
    }

    function testReentryCannotSteal() public {
        vm.prank(alice);
        vault.deposit{value: 10 ether}();
        Attacker attacker = new Attacker(vault);
        attacker.attack{value: 1 ether}();
        require(attacker.reentryAttempts() == 1, "attack was attempted");
        require(address(attacker).balance == 1 ether, "only its own deposit back");
        require(vault.balances(alice) == 10 ether, "victim untouched");
        require(address(vault).balance == 10 ether, "vault keeps victim funds");
        _assertInvariant();
    }

    function testOverdrawReverts() public {
        vm.prank(alice);
        vault.deposit{value: 1 ether}();
        vm.prank(alice);
        vm.expectRevert();
        vault.withdraw(2 ether);
        _assertInvariant();
    }

    function testInvariantAcrossSequence() public {
        vm.prank(alice);
        vault.deposit{value: 7 ether}();
        vm.prank(bob);
        vault.deposit{value: 3 ether}();
        vm.prank(alice);
        vault.withdraw(7 ether);
        require(vault.totalLiabilities() == 3 ether, "liabilities exact");
        require(
            vault.balances(alice) + vault.balances(bob) == vault.totalLiabilities(),
            "sum of balances equals liabilities"
        );
        _assertInvariant();
    }

}
