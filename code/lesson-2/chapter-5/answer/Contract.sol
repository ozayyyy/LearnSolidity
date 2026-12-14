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

    modifier onlyOwner() { require(msg.sender == owner, "not owner"); _; }
    modifier whenNotPaused() { require(!paused, "token is paused"); _; }

    constructor(uint256 initialSupply) {
        owner = msg.sender;
        totalSupply = initialSupply;
        balanceOf[msg.sender] = initialSupply;
    }
    function transfer(address to, uint256 amount) public returns (bool) {
        require(to != address(0), "transfer to zero address");
        require(!blacklisted[msg.sender] && !blacklisted[to], "blacklisted");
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
        require(!blacklisted[from] && !blacklisted[to], "blacklisted");
        uint256 allowed = allowance[from][msg.sender];
        require(allowed >= amount, "insufficient allowance");
        allowance[from][msg.sender] = allowed - amount;
        _move(from, to, amount);
        return true;
    }
    function mint(address to, uint256 amount) public onlyOwner whenNotPaused {
        require(to != address(0), "mint to zero address");
        require(!blacklisted[to], "blacklisted");
        totalSupply += amount;
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }
    function burn(uint256 amount) public whenNotPaused {
        require(!blacklisted[msg.sender], "blacklisted");
        require(balanceOf[msg.sender] >= amount, "insufficient balance");
        balanceOf[msg.sender] -= amount;
        totalSupply -= amount;
        emit Transfer(msg.sender, address(0), amount);
    }
    function setPaused(bool paused_) public onlyOwner {
        paused = paused_;
        emit PauseChanged(paused_);
    }
    function setBlacklisted(address account, bool blocked) public onlyOwner {
        blacklisted[account] = blocked;
        emit BlacklistChanged(account, blocked);
    }
    function _move(address from, address to, uint256 amount) internal whenNotPaused {
        require(balanceOf[from] >= amount, "insufficient balance");
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}
