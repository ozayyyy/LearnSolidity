// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SmartAccount {
    address public owner;
    address public entryPoint;

    constructor(address entryPoint_) {
        owner = msg.sender;
        entryPoint = entryPoint_;
    }

    function execute(address target, uint256 value, bytes calldata data)
        external
        returns (bytes memory)
    {
        require(msg.sender == owner || msg.sender == entryPoint, "not authorized");
        (bool ok, bytes memory result) = target.call{value: value}(data);
        require(ok, "call failed");
        return result;
    }

    receive() external payable {}
}
