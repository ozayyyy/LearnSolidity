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

contract Counter {
    uint256 public count;
    function inc() external payable { count++; }
    function boom() external pure { revert("boom"); }
    receive() external payable {}
}

contract ContractTest {
    Vm internal vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    SmartAccount internal account;
    Counter internal counter;
    address internal entryPoint = address(0xE171);
    address internal stranger = address(0xBAD);

    function setUp() public {
        account = new SmartAccount(entryPoint);
        counter = new Counter();
        vm.deal(address(account), 10 ether);
    }

    function testOwnerExecutes() public {
        account.execute(address(counter), 1 ether, abi.encodeWithSignature("inc()"));
        require(counter.count() == 1, "count");
        require(address(counter).balance == 1 ether, "value forwarded");
    }

    function testEntryPointExecutes() public {
        vm.prank(entryPoint);
        account.execute(address(counter), 0, abi.encodeWithSignature("inc()"));
        require(counter.count() == 1, "count");
    }

    function testStrangerCannotExecute() public {
        vm.prank(stranger);
        vm.expectRevert();
        account.execute(address(counter), 0, abi.encodeWithSignature("inc()"));
    }

    function testInnerFailureReverts() public {
        vm.expectRevert();
        account.execute(address(counter), 0, abi.encodeWithSignature("boom()"));
    }

}
