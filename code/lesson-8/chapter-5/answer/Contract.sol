// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract VaultV1 {
    // Storage layout v1: slot 0 = balances, slot 1 = totalDeposits.
    mapping(address => uint256) public balances;
    uint256 public totalDeposits;

    function deposit() external payable {
        require(msg.value > 0, "zero deposit");
        balances[msg.sender] += msg.value;
        totalDeposits += msg.value;
    }
}

contract VaultV2 {
    // V1 layout repeated exactly, in the same order and types...
    mapping(address => uint256) public balances;
    uint256 public totalDeposits;
    // ...then new variables APPENDED after them. Existing slots keep
    // their meaning; appended slots start at zero in a live proxy.
    mapping(address => uint256) public bonusPoints;
    mapping(address => bool) public bonusClaimed;
    uint256 public totalBonus;

    function deposit() external payable {
        require(msg.value > 0, "zero deposit");
        balances[msg.sender] += msg.value;
        totalDeposits += msg.value;
    }

    function claimBonus() external {
        require(!bonusClaimed[msg.sender], "bonus already claimed");
        require(balances[msg.sender] > 0, "no balance");
        bonusClaimed[msg.sender] = true;
        bonusPoints[msg.sender] += balances[msg.sender];
        totalBonus += balances[msg.sender];
    }
}

contract MiniProxy {
    // EIP-1967 implementation slot.
    bytes32 internal constant IMPL_SLOT =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;

    address public immutable admin;

    constructor(address implementation_) {
        require(implementation_ != address(0), "zero implementation");
        admin = msg.sender;
        assembly { sstore(IMPL_SLOT, implementation_) }
    }

    function implementation() public view returns (address impl) {
        assembly {
            impl := sload(IMPL_SLOT)
        }
    }

    function upgradeTo(address newImplementation) external {
        require(msg.sender == admin, "only admin");
        require(newImplementation != address(0), "zero implementation");
        assembly { sstore(IMPL_SLOT, newImplementation) }
    }

    fallback() external payable {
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
