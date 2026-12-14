// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract CounterLogic {
    uint256 public count;

    function increment() external {
        count += 1;
    }
}

contract CounterLogicV2 {
    uint256 public count;

    function increment() external {
        count += 2;
    }
}

contract AdminProxy {
    // EIP-1967 implementation slot (see previous chapter).
    bytes32 internal constant IMPL_SLOT =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    address public immutable admin;

    event Upgraded(address indexed newImplementation);

    constructor(address implementation_) {
        require(implementation_ != address(0), "zero implementation");
        admin = msg.sender;
        _setImplementation(implementation_);
    }

    function implementation() public view returns (address impl) {
        assembly {
            impl := sload(IMPL_SLOT)
        }
    }

    function upgradeTo(address newImplementation) external {
        // TODO 1: only the admin may upgrade; reject the zero address;
        // write the EIP-1967 slot and emit Upgraded.
    }

    function _setImplementation(address newImplementation) internal {
        assembly {
            sstore(IMPL_SLOT, newImplementation)
        }
    }

    fallback() external payable {
        // TODO 2: revert if msg.sender is the admin (transparent proxy),
        // otherwise delegatecall the current implementation.
        address impl = implementation();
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
