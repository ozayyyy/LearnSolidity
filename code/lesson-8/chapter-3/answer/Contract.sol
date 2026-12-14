// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract InitializableVault {
    address public owner;
    bool public initialized;
    uint256 public totalDeposits;

    /// @notice Constructor replacement: runs through the proxy, so these
    /// writes land in proxy storage. The flag makes it one-time only.
    function initialize(address owner_) external {
        require(!initialized, "already initialized");
        require(owner_ != address(0), "zero owner");
        initialized = true;
        owner = owner_;
    }

    function deposit() external payable {
        require(initialized, "not initialized");
        require(msg.value > 0, "zero deposit");
        totalDeposits += msg.value;
    }

    function withdraw(uint256 amount) external {
        require(msg.sender == owner, "only owner");
        require(amount <= address(this).balance, "insufficient balance");
        (bool ok, ) = payable(owner).call{value: amount}("");
        require(ok, "withdraw failed");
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
