// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by production AMM designs (e.g. Uniswap).
// NOT production code: do not deploy with real funds. The "token" side is
// an internal ledger of abstract units, not a real ERC-20.

contract SimpleAMM {
    uint256 public reserveEth;   // ETH held by the pool (wei)
    uint256 public reserveToken; // abstract token units held by the pool
    mapping(address => uint256) public tokenBalance; // token units owed to users
    mapping(address => uint256) public shares;       // LP shares per provider
    uint256 public totalShares;

    event LiquidityAdded(address indexed provider, uint256 ethAmount, uint256 tokenAmount);
    event LiquidityRemoved(address indexed provider, uint256 ethAmount, uint256 tokenAmount);
    event Swap(address indexed trader, uint256 amountIn, uint256 amountOut);

    function addLiquidity(uint256 tokenAmount) external payable returns (uint256 minted) {
        require(msg.value > 0, "no ETH");
        require(tokenAmount > 0, "no tokens");
        if (totalShares == 0) {
            minted = msg.value; // first deposit anchors the share price
        } else {
            uint256 byEth = (msg.value * totalShares) / reserveEth;
            uint256 byToken = (tokenAmount * totalShares) / reserveToken;
            minted = byEth < byToken ? byEth : byToken; // smaller side counts
        }
        require(minted > 0, "deposit too small");
        reserveEth += msg.value;
        reserveToken += tokenAmount;
        totalShares += minted;
        shares[msg.sender] += minted;
        emit LiquidityAdded(msg.sender, msg.value, tokenAmount);
    }

    function removeLiquidity(uint256 shareAmount)
        external returns (uint256 ethOut, uint256 tokenOut)
    {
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

    function swapEthForToken(uint256, uint256) external payable returns (uint256 amountOut) {
        // TODO(1): name the params (minOut, deadline); revert if expired
        //          or if amountOut < minOut, before changing any state.
        require(msg.value > 0, "zero input");
        amountOut = getAmountOut(msg.value, reserveEth, reserveToken);
        reserveEth += msg.value;
        reserveToken -= amountOut;
        tokenBalance[msg.sender] += amountOut;
        emit Swap(msg.sender, msg.value, amountOut);
    }

    function swapTokenForEth(uint256 tokenIn, uint256, uint256) external returns (uint256 amountOut) {
        // TODO(2): same deadline and minOut checks as TODO(1), in this direction.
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
