// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title SimpleLending - simplified teaching model, NOT production code.
/// @notice One contract, internal units only: no tokens move. `price` is
/// debt-units per collateral unit, scaled by 1e18, set by the admin.

contract SimpleLending {
    uint256 public constant MAX_LTV = 75; // percent
    uint256 public constant LIQUIDATION_THRESHOLD = 80; // percent

    address public admin;
    uint256 public price;
    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);
    event Borrowed(address indexed user, uint256 amount);
    event Repaid(address indexed user, uint256 amount);

    constructor(uint256 initialPrice) {
        require(initialPrice > 0, "price is zero");
        admin = msg.sender;
        price = initialPrice;
    }

    function setPrice(uint256 newPrice) external {
        require(msg.sender == admin, "only admin");
        require(newPrice > 0, "price is zero");
        price = newPrice;
    }

    function deposit(uint256 amount) external {
        require(amount > 0, "amount is zero");
        collateral[msg.sender] += amount;
        emit Deposited(msg.sender, amount);
    }

    function withdraw(uint256 amount) external {
        // TODO: as before - check the post-withdrawal position stays safe.
        revert("TODO");
    }

    function borrow(uint256 amount) external {
        // TODO: reject zero; require (debt + amount) * 100 to be at most
        // collateralValue(msg.sender) * MAX_LTV; then record the new debt.
        revert("TODO");
    }

    function repay(uint256 amount) external {
        // TODO: reject zero and overpayment, then reduce debt.
        revert("TODO");
    }

    function collateralValue(address user) public view returns (uint256) {
        return collateral[user] * price / 1e18;
    }
}
