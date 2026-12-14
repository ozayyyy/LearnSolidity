// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by production AMM designs (e.g. Uniswap).
// NOT production code: do not deploy with real funds. The "token" side is
// an internal ledger of abstract units, not a real ERC-20.

contract SimpleAMM {
    uint256 public reserveEth;   // ETH held by the pool (wei)
    uint256 public reserveToken; // abstract token units held by the pool

    event LiquidityAdded(address indexed provider, uint256 ethAmount, uint256 tokenAmount);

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

    function getAmountOut(uint256 amountIn, uint256 reserveIn, uint256 reserveOut)
        public pure returns (uint256)
    {
        // TODO(1): require amountIn > 0 and both reserves > 0.
        // TODO(2): return reserveOut * amountIn / (reserveIn + amountIn).
        amountIn; reserveIn; reserveOut;
        return 0;
    }

    function quoteEthForToken(uint256 ethIn) external view returns (uint256) {
        // TODO(3): quote ETH in, tokens out, using the current reserves.
        ethIn;
        return 0;
    }

    function quoteTokenForEth(uint256 tokenIn) external view returns (uint256) {
        // TODO(4): quote tokens in, ETH out (reserves swapped).
        tokenIn;
        return 0;
    }
}
