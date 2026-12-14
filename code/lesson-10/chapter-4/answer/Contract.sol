// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract StakingRewards {
    uint256 public rewardRate; // wei emitted per second, shared by all stakers
    uint256 public totalStaked;
    uint256 public rewardPerTokenStored;
    uint256 public lastUpdateTime;
    mapping(address => uint256) public staked;
    mapping(address => uint256) public rewards;
    mapping(address => uint256) public rewardPerTokenPaid;

    constructor(uint256 rewardRate_) {
        rewardRate = rewardRate_;
        lastUpdateTime = block.timestamp;
    }

    function fundRewards() external payable {}

    function rewardPerToken() public view returns (uint256) {
        if (totalStaked == 0) return rewardPerTokenStored;
        uint256 elapsed = block.timestamp - lastUpdateTime;
        return rewardPerTokenStored + (elapsed * rewardRate * 1e18) / totalStaked;
    }

    function earned(address account) public view returns (uint256) {
        uint256 growth = rewardPerToken() - rewardPerTokenPaid[account];
        return rewards[account] + (staked[account] * growth) / 1e18;
    }

    function stake() external payable {
        require(msg.value > 0, "zero stake");
        _settle(msg.sender);
        staked[msg.sender] += msg.value;
        totalStaked += msg.value;
    }

    function withdraw(uint256 amount) external {
        require(staked[msg.sender] >= amount, "insufficient stake");
        _settle(msg.sender);
        staked[msg.sender] -= amount;
        totalStaked -= amount;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "withdraw failed");
    }

    function claim() external {
        _settle(msg.sender);
        uint256 amount = rewards[msg.sender];
        require(amount > 0, "nothing to claim");
        rewards[msg.sender] = 0;
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "claim failed");
    }

    function _settle(address account) internal {
        rewardPerTokenStored = rewardPerToken();
        lastUpdateTime = block.timestamp;
        rewards[account] = earned(account);
        rewardPerTokenPaid[account] = rewardPerTokenStored;
    }
}
