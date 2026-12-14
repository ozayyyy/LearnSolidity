// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract CounterLogic {
    uint256 public count;

    function increment() external {
        count += 1;
    }
}

contract SimpleProxy {
    // Immutable: lives in bytecode, uses no storage slot, so it cannot
    // collide with CounterLogic.count in slot 0 of the proxy.
    address public immutable implementation;

    constructor(address implementation_) {
        require(implementation_ != address(0), "zero implementation");
        implementation = implementation_;
    }

    fallback() external payable {
        // TODO: delegatecall `implementation` with the full calldata.
        // Return the returndata on success, revert with it on failure.
        // Hint: calldatacopy, delegatecall, returndatacopy in assembly.
    }
}
