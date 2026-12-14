// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract BatchAccount {
    struct Call {
        address target;
        uint256 value;
        bytes data;
    }

    address public owner;

    constructor() {
        owner = msg.sender;
    }

    function executeBatch(Call[] calldata calls) external {
        require(msg.sender == owner, "not owner");
        require(calls.length > 0, "empty batch");
        for (uint256 i = 0; i < calls.length; i++) {
            (bool ok, ) = calls[i].target.call{value: calls[i].value}(calls[i].data);
            require(ok, "batch call failed"); // revert undoes earlier calls too
        }
    }

    receive() external payable {}
}
