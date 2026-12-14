// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract RateLimitedBridge {
    address public owner;
    address public relayer;
    uint256 public periodCap;
    uint256 public windowStart;
    uint256 public mintedInWindow;
    bool public paused;
    mapping(address => uint256) public balances;
    uint256 public totalMinted;

    uint256 public constant WINDOW = 1 days;

    event Minted(address indexed to, uint256 amount);
    event Paused();
    event Unpaused();
    event PeriodCapUpdated(uint256 newCap);

    constructor(address relayer_, uint256 periodCap_) {
        require(relayer_ != address(0), "zero relayer");
        owner = msg.sender;
        relayer = relayer_;
        periodCap = periodCap_;
        windowStart = block.timestamp;
    }

    /// @notice Mint, bounded by a per-window cap and the pause switch.
    function mint(address to, uint256 amount) external {
        require(msg.sender == relayer, "only relayer");
        require(!paused, "paused");
        require(to != address(0), "zero recipient");
        require(amount > 0, "zero amount");
        if (block.timestamp >= windowStart + WINDOW) {
            windowStart = block.timestamp;
            mintedInWindow = 0;
        }
        require(amount <= periodCap - mintedInWindow, "rate limit exceeded");
        mintedInWindow += amount;
        balances[to] += amount;
        totalMinted += amount;
        emit Minted(to, amount);
    }

    function pause() external {
        require(msg.sender == owner, "only owner");
        paused = true;
        emit Paused();
    }

    function unpause() external {
        require(msg.sender == owner, "only owner");
        paused = false;
        emit Unpaused();
    }

    function setPeriodCap(uint256 newCap) external {
        require(msg.sender == owner, "only owner");
        periodCap = newCap;
        emit PeriodCapUpdated(newCap);
    }
}
