// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by real projects.
// Original code for learning only -- NOT production code. Do not deploy with real funds.

contract SignedAccount {
    address public owner;
    uint256 public nonce;

    constructor(address owner_) {
        owner = owner_;
    }

    function opHash(address target, uint256 value, bytes calldata data, uint256 opNonce)
        public
        view
        returns (bytes32)
    {
        return keccak256(abi.encode(address(this), target, value, data, opNonce));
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
        require(opNonce == nonce, "bad nonce");
        address signer = ecrecover(opHash(target, value, data, opNonce), v, r, s);
        require(signer == owner, "bad signature");
        nonce++; // consume before the external call
        (bool ok, ) = target.call{value: value}(data);
        require(ok, "call failed");
    }

    receive() external payable {}
}
