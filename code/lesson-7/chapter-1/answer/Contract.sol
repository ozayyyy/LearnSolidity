// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract BridgeLock {
    mapping(address => uint256) public locked;
    uint256 public totalLocked;
    uint256 public nextNonce;

    event Locked(address indexed sender, uint256 amount, uint256 nonce);

    /// @notice Lock ETH on the source chain. The Locked event is the signal
    /// off-chain relayers watch before minting on the destination chain.
    function deposit() external payable {
        require(msg.value > 0, "zero deposit");
        locked[msg.sender] += msg.value;
        totalLocked += msg.value;
        uint256 nonce = nextNonce;
        nextNonce = nonce + 1;
        emit Locked(msg.sender, msg.value, nonce);
    }

    function lockedOf(address user) external view returns (uint256) {
        return locked[user];
    }
}
