// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by real projects. Not production code.

contract LessonToken {
    string public name = "Lesson Token";
    string public symbol = "LESSON";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    address public owner;
    bool public paused;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    mapping(address => bool) public blacklisted;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    event PauseChanged(bool paused);
    event BlacklistChanged(address indexed account, bool blacklisted);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "token is paused");
        _;
    }

    constructor(uint256 initialSupply) {
        owner = msg.sender;
        totalSupply = initialSupply;
        balanceOf[msg.sender] = initialSupply;
    }

    function transfer(address to, uint256 amount) public returns (bool) {
        require(to != address(0), "transfer to zero address");
        // TODO 5: revert if the sender or recipient is blacklisted, and
        // make the move respect the pause (see _move below).
        _move(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) public returns (bool) {
        require(spender != address(0), "approve zero address");
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        require(from != address(0) && to != address(0), "zero address");
        // TODO 5: revert if from or to is blacklisted.
        uint256 allowed = allowance[from][msg.sender];
        require(allowed >= amount, "insufficient allowance");
        allowance[from][msg.sender] = allowed - amount;
        _move(from, to, amount);
        return true;
    }

    function mint(address to, uint256 amount) public {
        // TODO 1: owner only, respect the pause, reject zero address and
        // blacklisted recipients, increase supply and balance, emit
        // Transfer from the zero address.
    }

    function burn(uint256 amount) public {
        // TODO 2: respect the pause, reject blacklisted callers and
        // amounts above the caller's balance, decrease balance and
        // supply, emit Transfer to the zero address.
    }

    function setPaused(bool paused_) public {
        // TODO 3: owner only; store the flag and emit PauseChanged.
    }

    function setBlacklisted(address account, bool blocked) public {
        // TODO 4: owner only; store the flag and emit BlacklistChanged.
    }

    function _move(address from, address to, uint256 amount) internal {
        // TODO 5: add the whenNotPaused modifier so every move respects
        // the pause.
        require(balanceOf[from] >= amount, "insufficient balance");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}
