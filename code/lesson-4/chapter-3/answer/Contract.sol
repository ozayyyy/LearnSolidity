// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by production AMM designs (e.g. Uniswap).
// NOT production code: do not deploy with real funds. The "token" side is
// an internal ledger of abstract units, not a real ERC-20.

contract SimpleAMM {
    uint256 public reserveEth;   // ETH held by the pool (wei)
    uint256 public reserveToken; // abstract token units held by the pool
    mapping(address => uint256) public tokenBalance; // token units owed to users

    event LiquidityAdded(address indexed provider, uint256 ethAmount, uint256 tokenAmount);
    event Swap(address indexed trader, uint256 amountIn, uint256 amountOut);

    function addLiquidity(uint256 tokenAmount) external payable {
        require(msg.value > 0, "no ETH");
        require(tokenAmount > 0, "no tokens");
        reserveEth += msg.value;
        reserveToken += tokenAmount;
        emit LiquidityAdded(msg.sender, msg.value, tokenAmount);
    }

    function getReserves() external view returns (uint256, uint256) {
        return (reserveEth, reserveToken);
    }

    // Constant-product quote with a 0.3% fee kept in the pool:
    // only 997/1000 of the input counts toward the curve.
    function getAmountOut(uint256 amountIn, uint256 reserveIn, uint256 reserveOut)
        public pure returns (uint256)
    {
        require(amountIn > 0, "zero input");
        require(reserveIn > 0 && reserveOut > 0, "empty pool");
        uint256 amountInWithFee = amountIn * 997;
        return (amountInWithFee * reserveOut) / (reserveIn * 1000 + amountInWithFee);
    }

    function quoteEthForToken(uint256 ethIn) external view returns (uint256) {
        return getAmountOut(ethIn, reserveEth, reserveToken);
    }

    function swapEthForToken() external payable returns (uint256 amountOut) {
        require(msg.value > 0, "zero input");
        amountOut = getAmountOut(msg.value, reserveEth, reserveToken);
        reserveEth += msg.value;
        reserveToken -= amountOut;
        tokenBalance[msg.sender] += amountOut;
        emit Swap(msg.sender, msg.value, amountOut);
    }

    function swapTokenForEth(uint256 tokenIn) external returns (uint256 amountOut) {
        require(tokenIn > 0, "zero input");
        require(tokenBalance[msg.sender] >= tokenIn, "insufficient tokens");
        amountOut = getAmountOut(tokenIn, reserveToken, reserveEth);
        tokenBalance[msg.sender] -= tokenIn;
        reserveToken += tokenIn;
        reserveEth -= amountOut;
        (bool ok, ) = msg.sender.call{value: amountOut}("");
        require(ok, "ETH transfer failed");
        emit Swap(msg.sender, tokenIn, amountOut);
    }
}
