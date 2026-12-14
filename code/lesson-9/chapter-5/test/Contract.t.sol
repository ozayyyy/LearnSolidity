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

contract ContractTest {
    Vm internal vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    SponsorshipPaymaster internal paymaster;
    address internal entryPoint = address(0xE171);
    address internal sponsor = address(0x590);
    address internal user = address(0x115E);
    address internal stranger = address(0xBAD);

    function setUp() public {
        paymaster = new SponsorshipPaymaster(entryPoint);
        vm.deal(sponsor, 10 ether);
        vm.prank(sponsor);
        paymaster.deposit{value: 5 ether}();
        vm.prank(sponsor);
        paymaster.approveAccount(user);
    }

    function testChargeDeductsBudget() public {
        vm.prank(entryPoint);
        address charged = paymaster.validateAndCharge(user, 2 ether);
        require(charged == sponsor, "sponsor returned");
        require(paymaster.budget(sponsor) == 3 ether, "budget deducted");
    }

    function testUnapprovedAccountReverts() public {
        vm.prank(entryPoint);
        vm.expectRevert();
        paymaster.validateAndCharge(stranger, 1 ether);
    }

    function testOverBudgetReverts() public {
        vm.prank(entryPoint);
        vm.expectRevert();
        paymaster.validateAndCharge(user, 6 ether);
    }

    function testOnlyEntryPointChargesAndSponsorWithdraws() public {
        vm.prank(stranger);
        vm.expectRevert();
        paymaster.validateAndCharge(user, 1 ether);
        uint256 before = sponsor.balance;
        vm.prank(sponsor);
        paymaster.withdrawBudget(5 ether);
        require(sponsor.balance == before + 5 ether, "budget reclaimed");
        require(paymaster.budget(sponsor) == 0, "budget empty");
    }

}
