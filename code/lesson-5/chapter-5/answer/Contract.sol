// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
/// @title SimpleLending - simplified teaching model, NOT production code.
/// @notice Internal units only, no tokens move; `price` is debt-units per collateral unit, 1e18-scaled, admin-set.
contract SimpleLending {
    uint256 public constant MAX_LTV = 75; // percent
    uint256 public constant LIQUIDATION_THRESHOLD = 80; // percent
    uint256 public constant RATE_PER_SECOND = 3e9; // 1e18-scaled, ~9.46%/yr
    uint256 public constant CLOSE_FACTOR = 50; // max % of debt per liquidation
    uint256 public constant LIQUIDATION_BONUS = 5; // extra % seized
    address public admin; uint256 public price;
    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;
    mapping(address => uint256) public lastAccrual;
    event Liquidated(address indexed borrower, address indexed liquidator, uint256 repaid, uint256 seized);
    constructor(uint256 initialPrice) {
        require(initialPrice > 0, "price is zero");
        admin = msg.sender; price = initialPrice;
    }
    function setPrice(uint256 newPrice) external { require(msg.sender == admin && newPrice > 0, "admin/zero"); price = newPrice; }
    function deposit(uint256 amount) external {
        require(amount > 0, "amount is zero");
        if (lastAccrual[msg.sender] == 0) lastAccrual[msg.sender] = block.timestamp;
        collateral[msg.sender] += amount;
    }
    function withdraw(uint256 amount) external {
        accrueInterest(msg.sender);
        require(amount > 0 && amount <= collateral[msg.sender], "bad amount");
        uint256 remaining = collateral[msg.sender] - amount;
        require(_value(remaining) * LIQUIDATION_THRESHOLD >= debt[msg.sender] * 100, "unsafe withdrawal");
        collateral[msg.sender] = remaining;
    }
    function borrow(uint256 amount) external {
        accrueInterest(msg.sender);
        require(amount > 0, "amount is zero");
        uint256 newDebt = debt[msg.sender] + amount;
        require(newDebt * 100 <= collateralValue(msg.sender) * MAX_LTV, "exceeds max LTV");
        debt[msg.sender] = newDebt;
    }
    function repay(uint256 amount) external {
        accrueInterest(msg.sender);
        require(amount > 0 && amount <= debt[msg.sender], "bad repay amount");
        debt[msg.sender] -= amount;
    }
    function accrueInterest(address user) public {
        uint256 last = lastAccrual[user];
        if (last == 0) { lastAccrual[user] = block.timestamp; return; }
        uint256 elapsed = block.timestamp - last;
        if (elapsed == 0) return;
        debt[user] += debt[user] * RATE_PER_SECOND * elapsed / 1e18;
        lastAccrual[user] = block.timestamp;
    }
    function currentDebt(address user) public view returns (uint256) {
        uint256 last = lastAccrual[user];
        if (last == 0 || debt[user] == 0) return debt[user];
        return debt[user] + debt[user] * RATE_PER_SECOND * (block.timestamp - last) / 1e18;
    }
    /// @notice Health factor, 1e18-scaled; below 1e18 is liquidatable.
    function getHealthFactor(address user) public view returns (uint256) {
        uint256 owed = currentDebt(user);
        if (owed == 0) return type(uint256).max;
        return collateralValue(user) * LIQUIDATION_THRESHOLD * 1e18 / (100 * owed);
    }
    /// @notice Repay part of an unhealthy debt; seize collateral worth the
    /// repayment plus bonus, credited to the liquidator's balance.
    function liquidate(address borrower, uint256 repayAmount) external {
        require(borrower != msg.sender, "cannot liquidate yourself");
        accrueInterest(borrower);
        require(getHealthFactor(borrower) < 1e18, "position is healthy");
        require(repayAmount > 0 && repayAmount * 100 <= debt[borrower] * CLOSE_FACTOR, "bad repay amount");
        uint256 seized = repayAmount * (100 + LIQUIDATION_BONUS) * 1e18 / (100 * price);
        require(seized <= collateral[borrower], "not enough collateral to seize");
        debt[borrower] -= repayAmount;
        collateral[borrower] -= seized;
        collateral[msg.sender] += seized;
        emit Liquidated(borrower, msg.sender, repayAmount, seized);
    }
    function collateralValue(address user) public view returns (uint256) { return _value(collateral[user]); }
    function _value(uint256 amount) internal view returns (uint256) { return amount * price / 1e18; }
}
