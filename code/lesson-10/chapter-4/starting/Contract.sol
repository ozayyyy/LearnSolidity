// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract StakingRewards {
    uint256 public rewardRate;
    uint256 public totalStaked;
    uint256 public rewardPerTokenStored;
    uint256 public lastUpdateTime;
    mapping(address => uint256) public staked;
    mapping(address => uint256) public rewards;
    mapping(address => uint256) public rewardPerTokenPaid;

    constructor(uint256 rewardRate_) {
        // TODO: store rate; start the clock.
        rewardRate_;
    }

    function fundRewards() external payable {
        revert("TODO");
    }

    function rewardPerToken() public view returns (uint256) {
        // TODO: stored + elapsed * rate * 1e18 / totalStaked.
        revert("TODO");
    }

    function earned(address account) public view returns (uint256) {
        // TODO: settled rewards + stake * accumulator growth / 1e18.
        account;
        revert("TODO");
    }

    function stake() external payable {
        // TODO: settle, then add stake.
        revert("TODO");
    }

    function withdraw(uint256 amount) external {
        // TODO: settle, reduce stake, then send principal.
        amount;
        revert("TODO");
    }

    function claim() external {
        // TODO: settle, zero rewards, then send.
        revert("TODO");
    }
}
