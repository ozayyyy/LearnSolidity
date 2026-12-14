// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title SimpleLending - simplified teaching model, NOT production code.
/// @notice One contract, internal units only: no tokens move. `price` is
/// debt-units per collateral unit, scaled by 1e18, set by the admin.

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
        // TODO: only the admin may set a non-zero price.
        revert("TODO");
    }

    function deposit(uint256 amount) external {
        // TODO: reject zero, credit collateral[msg.sender], emit Deposited.
        revert("TODO");
    }

    function withdraw(uint256 amount) external {
        // TODO: reject zero / over-balance, then check the remaining
        // collateral value * 80 still covers debt * 100 before debiting.
        revert("TODO");
    }

    function collateralValue(address user) public view returns (uint256) {
        // TODO: collateral[user] * price / 1e18.
        revert("TODO");
    }
}
