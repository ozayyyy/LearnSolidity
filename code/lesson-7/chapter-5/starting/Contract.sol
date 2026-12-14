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
        // TODO 1: set owner to deployer, store relayer and cap,
        // and start the first window now.
    }

    function mint(address to, uint256 amount) external {
        // TODO 2: relayer only, not paused; reset an expired window;
        // revert if amount exceeds the remaining cap; then mint.
    }

    function pause() external {
        // TODO 3: owner only; set paused and emit Paused.
    }

    function unpause() external {
        // TODO 4: owner only; clear paused and emit Unpaused.
    }

    function setPeriodCap(uint256 newCap) external {
        // TODO 5: owner only; store the cap and emit PeriodCapUpdated.
    }
}
