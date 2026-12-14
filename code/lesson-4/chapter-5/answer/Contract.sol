// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// Simplified teaching model inspired by production AMM designs (e.g. Uniswap).
// NOT production. The token side is an internal ledger, not a real ERC-20.
contract SimpleAMM {
    uint256 public reserveEth;
    uint256 public reserveToken;
    mapping(address => uint256) public tokenBalance;
    mapping(address => uint256) public shares;
    uint256 public totalShares;
    event LiquidityAdded(address indexed provider, uint256 ethAmount, uint256 tokenAmount);
    event LiquidityRemoved(address indexed provider, uint256 ethAmount, uint256 tokenAmount);
    event Swap(address indexed trader, uint256 amountIn, uint256 amountOut);
    function addLiquidity(uint256 tokenAmount) external payable returns (uint256 minted) {
        require(msg.value > 0, "no ETH");
        require(tokenAmount > 0, "no tokens");
        // First deposit anchors share price; later mints use the smaller side.
        uint256 byEth = totalShares == 0 ? msg.value : (msg.value * totalShares) / reserveEth;
        uint256 byToken = totalShares == 0 ? msg.value : (tokenAmount * totalShares) / reserveToken;
        minted = byEth < byToken ? byEth : byToken;
        require(minted > 0, "deposit too small");
        reserveEth += msg.value;
        reserveToken += tokenAmount;
        totalShares += minted;
        shares[msg.sender] += minted;
        emit LiquidityAdded(msg.sender, msg.value, tokenAmount);
    }
    function removeLiquidity(uint256 shareAmount) external returns (uint256 ethOut, uint256 tokenOut) {
        require(shareAmount > 0, "zero shares");
        require(shares[msg.sender] >= shareAmount, "insufficient shares");
        ethOut = (shareAmount * reserveEth) / totalShares;
        tokenOut = (shareAmount * reserveToken) / totalShares;
        shares[msg.sender] -= shareAmount; // burn before paying out
        totalShares -= shareAmount;
        reserveEth -= ethOut;
        reserveToken -= tokenOut;
        tokenBalance[msg.sender] += tokenOut;
        (bool ok, ) = msg.sender.call{value: ethOut}("");
        require(ok, "ETH transfer failed");
        emit LiquidityRemoved(msg.sender, ethOut, tokenOut);
    }
    function getReserves() external view returns (uint256, uint256) { return (reserveEth, reserveToken); }
    // Constant-product quote with 0.3% fee: only 997/1000 of input counts.
    function getAmountOut(uint256 amountIn, uint256 reserveIn, uint256 reserveOut) public pure returns (uint256) {
        require(amountIn > 0, "zero input");
        require(reserveIn > 0 && reserveOut > 0, "empty pool");
        uint256 inWithFee = amountIn * 997;
        return (inWithFee * reserveOut) / (reserveIn * 1000 + inWithFee);
    }
    function quoteEthForToken(uint256 ethIn) external view returns (uint256) {
        return getAmountOut(ethIn, reserveEth, reserveToken);
    }
    function swapEthForToken(uint256 minOut, uint256 deadline) external payable returns (uint256 amountOut) {
        require(block.timestamp <= deadline, "expired");
        require(msg.value > 0, "zero input");
        amountOut = getAmountOut(msg.value, reserveEth, reserveToken);
        require(amountOut >= minOut, "slippage");
        reserveEth += msg.value;
        reserveToken -= amountOut;
        tokenBalance[msg.sender] += amountOut;
        emit Swap(msg.sender, msg.value, amountOut);
    }
    function swapTokenForEth(uint256 tokenIn, uint256 minOut, uint256 deadline) external returns (uint256 amountOut) {
        require(block.timestamp <= deadline, "expired");
        require(tokenIn > 0, "zero input");
        require(tokenBalance[msg.sender] >= tokenIn, "insufficient tokens");
        amountOut = getAmountOut(tokenIn, reserveToken, reserveEth);
        require(amountOut >= minOut, "slippage");
        tokenBalance[msg.sender] -= tokenIn;
        reserveToken += tokenIn;
        reserveEth -= amountOut;
        (bool ok, ) = msg.sender.call{value: amountOut}("");
        require(ok, "ETH transfer failed");
        emit Swap(msg.sender, tokenIn, amountOut);
    }
}
