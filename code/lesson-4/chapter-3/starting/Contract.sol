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

    // TODO(1): add the 0.3% fee: scale the input by 997/1000 in the formula.
    // Constant-product quote, no fee yet: out keeps (x + in) * (y - out) >= x * y.
    function getAmountOut(uint256 amountIn, uint256 reserveIn, uint256 reserveOut)
        public pure returns (uint256)
    {
        require(amountIn > 0, "zero input");
        require(reserveIn > 0 && reserveOut > 0, "empty pool");
        return (reserveOut * amountIn) / (reserveIn + amountIn);
    }

    function quoteEthForToken(uint256 ethIn) external view returns (uint256) {
        return getAmountOut(ethIn, reserveEth, reserveToken);
    }

    function quoteTokenForEth(uint256 tokenIn) external view returns (uint256) {
        return getAmountOut(tokenIn, reserveToken, reserveEth);
    }

    mapping(address => uint256) public tokenBalance;

    event Swap(address indexed trader, uint256 amountIn, uint256 amountOut);

    function swapEthForToken() external payable returns (uint256) {
        // TODO(2): require msg.value > 0 and quote the token output.
        // TODO(3): update both reserves, credit tokenBalance[msg.sender],
        //          emit Swap, and return the output.
        return 0;
    }

    function swapTokenForEth(uint256 tokenIn) external returns (uint256) {
        // TODO(4): require tokenIn > 0 and tokenBalance covers it; quote ETH out.
        // TODO(5): debit tokenBalance and update reserves BEFORE sending ETH
        //          with call; revert if the send fails; emit Swap; return output.
        tokenIn;
        return 0;
    }
}
