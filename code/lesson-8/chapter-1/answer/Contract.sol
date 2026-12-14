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

    /// @notice Forward every call to the logic contract. delegatecall runs
    /// its code against THIS contract's storage, so count lives here.
    fallback() external payable {
        address impl = implementation;
        assembly {
            calldatacopy(0, 0, calldatasize())
            let ok := delegatecall(gas(), impl, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch ok
            case 0 { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }
}
