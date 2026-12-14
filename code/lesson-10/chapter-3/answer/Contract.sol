// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract Timelock {
    uint256 public constant DELAY = 2 days;
    address public admin;
    mapping(bytes32 => bool) public queued;

    constructor() {
        admin = msg.sender;
    }

    function queue(address target, uint256 value, bytes calldata data)
        external
        returns (bytes32 id, uint256 eta)
    {
        require(msg.sender == admin, "not admin");
        eta = block.timestamp + DELAY;
        id = keccak256(abi.encode(target, value, data, eta));
        queued[id] = true;
    }

    function execute(address target, uint256 value, bytes calldata data, uint256 eta)
        external
    {
        bytes32 id = keccak256(abi.encode(target, value, data, eta));
        require(queued[id], "not queued");
        require(block.timestamp >= eta, "too early");
        queued[id] = false; // consume before calling out
        (bool ok, ) = target.call{value: value}(data);
        require(ok, "execution failed");
    }

    function cancel(bytes32 id) external {
        require(msg.sender == admin, "not admin");
        queued[id] = false;
    }

    receive() external payable {}
}
