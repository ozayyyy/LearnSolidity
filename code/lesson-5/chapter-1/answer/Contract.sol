// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
/// @title SimpleLending - simplified teaching model, NOT production code.
/// @notice Internal units only, no tokens move; `price` is debt-units per collateral unit, 1e18-scaled, admin-set.

contract SimpleLending {
    uint256 public constant LIQUIDATION_THRESHOLD = 80; // percent
    address public admin;
    uint256 public price;
    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;
    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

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
        emit Deposited(msg.sender, amount);
    }

    function withdraw(uint256 amount) external {
        require(amount > 0 && amount <= collateral[msg.sender], "bad amount");
        uint256 remaining = collateral[msg.sender] - amount;
        // Safety check on the post-withdrawal position.
        require(_value(remaining) * LIQUIDATION_THRESHOLD >= debt[msg.sender] * 100, "unsafe withdrawal");
        collateral[msg.sender] = remaining;
        emit Withdrawn(msg.sender, amount);
    }

    function collateralValue(address user) public view returns (uint256) {
        return _value(collateral[user]);
    }

    function _value(uint256 amount) internal view returns (uint256) {
        return amount * price / 1e18;
    }
}
