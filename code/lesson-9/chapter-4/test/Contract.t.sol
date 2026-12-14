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

    BatchAccount internal account;
    Counter internal counter;
    address internal stranger = address(0xBAD);

    function setUp() public {
        account = new BatchAccount();
        counter = new Counter();
        vm.deal(address(account), 10 ether);
    }

    function _batch(uint256 n) internal view returns (BatchAccount.Call[] memory calls) {
        calls = new BatchAccount.Call[](n);
        for (uint256 i = 0; i < n; i++) {
            calls[i] = BatchAccount.Call(
                address(counter), 1 ether, abi.encodeWithSignature("inc()")
            );
        }
    }

    function testBatchExecutesAll() public {
        account.executeBatch(_batch(3));
        require(counter.count() == 3, "all ran");
        require(address(counter).balance == 3 ether, "values sent");
    }

    function testBatchIsAtomic() public {
        BatchAccount.Call[] memory calls = _batch(2);
        calls[1].data = abi.encodeWithSignature("boom()");
        vm.expectRevert();
        account.executeBatch(calls);
        require(counter.count() == 0, "first call rolled back");
        require(address(counter).balance == 0, "value rolled back");
    }

    function testStrangerAndEmptyRevert() public {
        vm.prank(stranger);
        vm.expectRevert();
        account.executeBatch(_batch(1));
        vm.expectRevert();
        account.executeBatch(_batch(0));
    }

}
