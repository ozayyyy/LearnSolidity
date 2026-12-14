// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Simplified teaching model inspired by production AMM designs (e.g. Uniswap).
// NOT production code: do not deploy with real funds. The "token" side is
// an internal ledger of abstract units, not a real ERC-20.

contract SimpleAMM {
    uint256 public reserveEth;
    uint256 public reserveToken;

    event LiquidityAdded(address indexed provider, uint256 ethAmount, uint256 tokenAmount);

    function addLiquidity(uint256 tokenAmount) external payable {
        // TODO(1): require both msg.value and tokenAmount are above zero.
        // TODO(2): add msg.value to reserveEth and tokenAmount to reserveToken.
        // TODO(3): emit LiquidityAdded.
        tokenAmount;
    }

    function getReserves() external view returns (uint256, uint256) {
        // TODO(4): return (reserveEth, reserveToken).
        return (0, 0);
    }
}
