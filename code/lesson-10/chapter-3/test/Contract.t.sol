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

    Timelock internal timelock;
    Counter internal counter;
    address internal stranger = address(0xBAD);
    bytes internal callData;

    function setUp() public {
        timelock = new Timelock();
        counter = new Counter();
        vm.deal(address(timelock), 10 ether);
        callData = abi.encodeWithSignature("inc()");
    }

    function testExecuteAfterDelay() public {
        (, uint256 eta) = timelock.queue(address(counter), 1 ether, callData);
        vm.warp(block.timestamp + 2 days);
        timelock.execute(address(counter), 1 ether, callData, eta);
        require(counter.count() == 1, "executed");
        require(address(counter).balance == 1 ether, "value sent");
    }

    function testEarlyExecuteReverts() public {
        (, uint256 eta) = timelock.queue(address(counter), 0, callData);
        vm.warp(block.timestamp + 1 days);
        vm.expectRevert();
        timelock.execute(address(counter), 0, callData, eta);
    }

    function testDoubleExecuteAndCancelRevert() public {
        (bytes32 id, uint256 eta) = timelock.queue(address(counter), 0, callData);
        vm.warp(block.timestamp + 2 days);
        timelock.execute(address(counter), 0, callData, eta);
        vm.expectRevert();
        timelock.execute(address(counter), 0, callData, eta);
        (bytes32 id2, uint256 eta2) = timelock.queue(address(counter), 0, callData);
        timelock.cancel(id2);
        vm.warp(block.timestamp + 2 days);
        vm.expectRevert();
        timelock.execute(address(counter), 0, callData, eta2);
        require(id != id2, "distinct actions");
    }

    function testStrangerCannotQueue() public {
        vm.prank(stranger);
        vm.expectRevert();
        timelock.queue(address(counter), 0, callData);
    }

}
