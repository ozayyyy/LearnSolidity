// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract BridgeMint {
    address public relayer;
    mapping(address => uint256) public balances;
    uint256 public totalMinted;

    event Minted(address indexed to, uint256 amount);

    constructor(address relayer_) {
        require(relayer_ != address(0), "zero relayer");
        relayer = relayer_;
    }

    /// @notice Mint the destination-side representation. Only the trusted
    /// relayer, assumed to have verified the source-chain lock, may call.
    function mint(address to, uint256 amount) external {
        require(msg.sender == relayer, "only relayer");
        require(to != address(0), "zero recipient");
        require(amount > 0, "zero amount");
        balances[to] += amount;
        totalMinted += amount;
        emit Minted(to, amount);
    }

    function balanceOf(address user) external view returns (uint256) {
        return balances[user];
    }
}
