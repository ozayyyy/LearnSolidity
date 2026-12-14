// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract LessonToken {
    string public name = "Lesson Token";
    string public symbol = "LESSON";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;

    event Transfer(address indexed from, address indexed to, uint256 value);

    constructor(uint256 initialSupply) {
        // TODO 1: set totalSupply to initialSupply.
        // TODO 2: credit initialSupply to balanceOf[msg.sender] and
        // emit Transfer(address(0), msg.sender, initialSupply).
    }
}
