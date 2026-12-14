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

    SessionAccount internal account;
    Counter internal counter;
    address internal key = address(0x5E55);
    address internal stranger = address(0xBAD);

    function setUp() public {
        account = new SessionAccount();
        counter = new Counter();
        vm.deal(address(account), 10 ether);
        account.addSession(key, 3 ether, block.timestamp + 1 days);
    }

    function testSessionKeyExecutesWithinCap() public {
        vm.prank(key);
        account.executeWithSession(address(counter), 2 ether, abi.encodeWithSignature("inc()"));
        (, uint256 spent, , ) = account.sessions(key);
        require(counter.count() == 1, "count");
        require(spent == 2 ether, "spent tracked");
    }

    function testOverCapReverts() public {
        vm.prank(key);
        account.executeWithSession(address(counter), 2 ether, abi.encodeWithSignature("inc()"));
        vm.prank(key);
        vm.expectRevert();
        account.executeWithSession(address(counter), 2 ether, abi.encodeWithSignature("inc()"));
    }

    function testExpiredSessionReverts() public {
        vm.warp(block.timestamp + 2 days);
        vm.prank(key);
        vm.expectRevert();
        account.executeWithSession(address(counter), 0, abi.encodeWithSignature("inc()"));
    }

    function testRevokedAndStrangerRevert() public {
        account.revokeSession(key);
        vm.prank(key);
        vm.expectRevert();
        account.executeWithSession(address(counter), 0, abi.encodeWithSignature("inc()"));
        vm.prank(stranger);
        vm.expectRevert();
        account.executeWithSession(address(counter), 0, abi.encodeWithSignature("inc()"));
    }

}
