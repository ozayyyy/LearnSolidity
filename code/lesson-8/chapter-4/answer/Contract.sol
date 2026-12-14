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

    /// @notice Only the admin may upgrade. Users have no path to this.
    function upgradeTo(address newImplementation) external {
        require(msg.sender == admin, "only admin");
        require(newImplementation != address(0), "zero implementation");
        _setImplementation(newImplementation);
        emit Upgraded(newImplementation);
    }

    function _setImplementation(address newImplementation) internal {
        assembly {
            sstore(IMPL_SLOT, newImplementation)
        }
    }

    /// @notice Transparent pattern: the admin administers but never uses
    /// the logic through the proxy; everyone else is forwarded.
    fallback() external payable {
        require(msg.sender != admin, "admin cannot call logic");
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
