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

    SignedAccount internal account;
    Counter internal counter;
    uint256 internal ownerKey = 0xA11CE;
    bytes internal callData;

    function setUp() public {
        account = new SignedAccount(vm.addr(ownerKey));
        counter = new Counter();
        vm.deal(address(account), 10 ether);
        callData = abi.encodeWithSignature("inc()");
    }

    function _sign(uint256 key, uint256 opNonce) internal returns (uint8, bytes32, bytes32) {
        return vm.sign(key, account.opHash(address(counter), 1 ether, callData, opNonce));
    }

    function testValidSignedOpExecutes() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(ownerKey, 0);
        account.executeSigned(address(counter), 1 ether, callData, 0, v, r, s);
        require(counter.count() == 1, "count");
        require(account.nonce() == 1, "nonce consumed");
    }

    function testReplayReverts() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(ownerKey, 0);
        account.executeSigned(address(counter), 1 ether, callData, 0, v, r, s);
        vm.expectRevert();
        account.executeSigned(address(counter), 1 ether, callData, 0, v, r, s);
    }

    function testWrongSignerReverts() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(0xBAD5, 0);
        vm.expectRevert();
        account.executeSigned(address(counter), 1 ether, callData, 0, v, r, s);
    }

    function testFutureNonceReverts() public {
        (uint8 v, bytes32 r, bytes32 s) = _sign(ownerKey, 5);
        vm.expectRevert();
        account.executeSigned(address(counter), 1 ether, callData, 5, v, r, s);
    }

}
