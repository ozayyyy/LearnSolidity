// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract InitializableVault {
    address public owner;
    bool public initialized;
    uint256 public totalDeposits;

    function initialize(address owner_) external {
        // TODO 1: revert if already initialized or owner_ is zero;
        // otherwise set owner and flip the initialized flag.
    }

    function deposit() external payable {
        // TODO 2: revert before initialization; add msg.value to
        // totalDeposits.
    }

    function withdraw(uint256 amount) external {
        // TODO 3: only the owner; send `amount` wei to the owner.
    }
}

contract MiniProxy {
    address public immutable implementation;

    constructor(address implementation_) {
        require(implementation_ != address(0), "zero implementation");
        implementation = implementation_;
    }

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
