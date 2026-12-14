// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract GuardianBridge {
    mapping(address => bool) public isGuardian;
    uint256 public guardianCount;
    uint256 public threshold;
    mapping(bytes32 => uint256) public approvalCount;
    mapping(bytes32 => mapping(address => bool)) public hasApproved;
    mapping(bytes32 => bool) public executed;
    mapping(address => uint256) public balances;
    uint256 public totalMinted;

    event Approved(bytes32 indexed messageId, address indexed guardian, uint256 count);
    event Executed(bytes32 indexed messageId, address indexed to, uint256 amount);

    constructor(address[] memory guardians_, uint256 threshold_) {
        require(guardians_.length > 0, "no guardians");
        require(threshold_ > 0 && threshold_ <= guardians_.length, "bad threshold");
        for (uint256 i = 0; i < guardians_.length; i++) {
            address g = guardians_[i];
            require(g != address(0), "zero guardian");
            require(!isGuardian[g], "duplicate guardian");
            isGuardian[g] = true;
        }
        guardianCount = guardians_.length;
        threshold = threshold_;
    }

    /// @notice A guardian attests that the source-chain event happened.
    function approve(bytes32 messageId) external {
        require(isGuardian[msg.sender], "only guardian");
        require(!hasApproved[messageId][msg.sender], "already approved");
        hasApproved[messageId][msg.sender] = true;
        approvalCount[messageId] += 1;
        emit Approved(messageId, msg.sender, approvalCount[messageId]);
    }

    /// @notice Anyone may execute once a threshold of guardians approved.
    function execute(bytes32 messageId, address to, uint256 amount) external {
        require(to != address(0), "zero recipient");
        require(amount > 0, "zero amount");
        require(!executed[messageId], "already executed");
        require(approvalCount[messageId] >= threshold, "below threshold");
        executed[messageId] = true;
        balances[to] += amount;
        totalMinted += amount;
        emit Executed(messageId, to, amount);
    }
}
