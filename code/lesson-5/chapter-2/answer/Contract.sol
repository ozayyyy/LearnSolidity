// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
/// @title SimpleLending - simplified teaching model, NOT production code.
/// @notice Internal units only, no tokens move; `price` is debt-units per collateral unit, 1e18-scaled, admin-set.

contract SimpleLending {
    uint256 public constant MAX_LTV = 75; // percent
    uint256 public constant LIQUIDATION_THRESHOLD = 80; // percent
    address public admin;
    uint256 public price;
    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;
    event Borrowed(address indexed user, uint256 amount);
    event Repaid(address indexed user, uint256 amount);

    constructor(uint256 initialPrice) {
        require(initialPrice > 0, "price is zero");
        admin = msg.sender;
        price = initialPrice;
    }

    function setPrice(uint256 newPrice) external {
        require(msg.sender == admin && newPrice > 0, "only admin / zero price");
        price = newPrice;
    }

    function deposit(uint256 amount) external {
        require(amount > 0, "amount is zero");
        collateral[msg.sender] += amount;
    }

    function withdraw(uint256 amount) external {
        require(amount > 0 && amount <= collateral[msg.sender], "bad amount");
        uint256 remaining = collateral[msg.sender] - amount;
        require(_value(remaining) * LIQUIDATION_THRESHOLD >= debt[msg.sender] * 100, "unsafe withdrawal");
        collateral[msg.sender] = remaining;
    }

    function borrow(uint256 amount) external {
        require(amount > 0, "amount is zero");
        uint256 newDebt = debt[msg.sender] + amount;
        require(newDebt * 100 <= collateralValue(msg.sender) * MAX_LTV, "exceeds max LTV");
        debt[msg.sender] = newDebt;
        emit Borrowed(msg.sender, amount);
    }

    function repay(uint256 amount) external {
        require(amount > 0 && amount <= debt[msg.sender], "bad repay amount");
        debt[msg.sender] -= amount;
        emit Repaid(msg.sender, amount);
    }

    function collateralValue(address user) public view returns (uint256) {
        return _value(collateral[user]);
    }

    function _value(uint256 amount) internal view returns (uint256) {
        return amount * price / 1e18;
    }
}
