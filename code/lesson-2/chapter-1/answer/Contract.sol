// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract LessonToken {
    // Metadata wallets use to display the token.
    string public name = "Lesson Token";
    string public symbol = "LESSON";
    uint8 public decimals = 18;

    // The ledger: total units in existence, and each account's balance.
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;

    // Announced when tokens move, including the initial creation below.
    event Transfer(address indexed from, address indexed to, uint256 value);

    constructor(uint256 initialSupply) {
        // Create the whole initial supply in one step.
        totalSupply = initialSupply;
        // Credit it all to the deployer, who distributes it from here.
        balanceOf[msg.sender] = initialSupply;
        // Minting is shown as a transfer from the zero address.
        emit Transfer(address(0), msg.sender, initialSupply);
    }
}
