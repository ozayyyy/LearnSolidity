// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title PriceConsumer - simplified teaching model, NOT production code.
/// @notice Reads prices through a minimal feed interface defined here.
interface IPriceFeed {
    function decimals() external view returns (uint8);
    function latestRoundData()
        external
        view
        returns (uint80 roundId, int256 answer, uint256 startedAt, uint256 updatedAt, uint80 answeredInRound);
}

contract PriceConsumer {
    IPriceFeed public primaryFeed;
    IPriceFeed public fallbackFeed;
    address public admin;
    uint256 public heartbeat;
    event FeedsUpdated(address indexed primary, address indexed fallbackFeed);

    constructor(address primary_, address fallback_, uint256 heartbeat_) {
        require(primary_ != address(0) && heartbeat_ > 0, "bad config");
        primaryFeed = IPriceFeed(primary_);
        fallbackFeed = IPriceFeed(fallback_);
        admin = msg.sender;
        heartbeat = heartbeat_;
    }
    function setFeeds(address primary_, address fallback_) external {
        require(msg.sender == admin && primary_ != address(0), "only admin / zero primary");
        primaryFeed = IPriceFeed(primary_);
        fallbackFeed = IPriceFeed(fallback_);
        emit FeedsUpdated(primary_, fallback_);
    }
    function getPrice() public view returns (uint256) {
        // TODO: return the price from getPriceWithSource().
        revert("TODO");
    }
    function getPriceWithSource() public view returns (uint256 price, bool usedFallback) {
        // TODO: try the primary feed; if unusable, try the fallback;
        // revert only when neither yields a fresh, valid price.
        revert("TODO");
    }
    function _tryFeed(IPriceFeed feed_) internal view returns (bool ok, uint256 price) {
        // TODO: use try/catch around latestRoundData and decimals; apply
        // the positivity, staleness, and round checks from last chapter,
        // returning (false, 0) instead of reverting on any failure.
        revert("TODO");
    }
    function _normalize(uint256 raw, uint8 feedDecimals) internal pure returns (uint256) {
        if (feedDecimals == 18) return raw;
        if (feedDecimals < 18) return raw * 10 ** (18 - feedDecimals);
        return raw / 10 ** (feedDecimals - 18);
    }
}
