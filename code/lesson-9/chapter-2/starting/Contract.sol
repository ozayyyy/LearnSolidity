// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SignedAccount {
    address public owner;
    uint256 public nonce;

    constructor(address owner_) {
        // TODO: store the owner.
        owner_;
    }

    function opHash(address target, uint256 value, bytes calldata data, uint256 opNonce)
        public
        view
        returns (bytes32)
    {
        // TODO: hash this account, target, value, data and nonce together.
        target; value; data; opNonce;
        revert("TODO");
    }

    function executeSigned(
        address target,
        uint256 value,
        bytes calldata data,
        uint256 opNonce,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        // TODO: check nonce, recover signer, require owner, consume nonce, execute.
        target; value; data; opNonce; v; r; s;
        revert("TODO");
    }

    receive() external payable {}
}
