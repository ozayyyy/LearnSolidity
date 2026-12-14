// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract BridgeMint {
    address public relayer;
    mapping(address => uint256) public balances;
    uint256 public totalMinted;

    event Minted(address indexed to, uint256 amount);

    constructor(address relayer_) {
        // TODO 1: revert if relayer_ is zero, then store it.
    }

    function mint(address to, uint256 amount) external {
        // TODO 2: only the relayer may mint; reject zero address and zero
        // amount; credit balances[to] and totalMinted; emit Minted.
    }

    function balanceOf(address user) external view returns (uint256) {
        // TODO 3: return the user's minted balance.
        return 0;
    }
}
