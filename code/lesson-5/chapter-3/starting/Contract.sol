// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title SimpleLending - simplified teaching model, NOT production code.
/// @notice One contract, internal units only: no tokens move. `price` is
/// debt-units per collateral unit, scaled by 1e18, set by the admin.

contract SimpleLending {
    uint256 public constant MAX_LTV = 75; // percent
    uint256 public constant LIQUIDATION_THRESHOLD = 80; // percent
    uint256 public constant RATE_PER_SECOND = 3e9; // 1e18-scaled, ~9.46%/yr

    address public admin;
    uint256 public price;
    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;
    mapping(address => uint256) public lastAccrual;

    event Borrowed(address indexed user, uint256 amount);
    event Repaid(address indexed user, uint256 amount);
    event InterestAccrued(address indexed user, uint256 interest);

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
        if (lastAccrual[msg.sender] == 0) lastAccrual[msg.sender] = block.timestamp;
        collateral[msg.sender] += amount;
    }

    function withdraw(uint256 amount) external {
        // TODO: accrue first, then the usual safety-checked withdrawal.
        revert("TODO");
    }

    function borrow(uint256 amount) external {
        // TODO: accrue first, then the max-LTV-checked borrow.
        revert("TODO");
    }

    function repay(uint256 amount) external {
        // TODO: accrue first, then repay against the fresh debt.
        revert("TODO");
    }

    function accrueInterest(address user) public {
        // TODO: if lastAccrual is 0, initialise it and return. Otherwise add
        // debt * RATE_PER_SECOND * elapsed / 1e18 and update lastAccrual.
        revert("TODO");
    }

    function currentDebt(address user) public view returns (uint256) {
        // TODO: stored debt plus interest for the elapsed time, read-only.
        revert("TODO");
    }

    function collateralValue(address user) public view returns (uint256) {
        return collateral[user] * price / 1e18;
    }
}
