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
        fallbackFeed = IPriceFeed(fallback_); // may be zero: then no fallback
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
        (uint256 price, ) = getPriceWithSource();
        return price;
    }
    /// @notice Primary price if usable, otherwise the fallback's.
    function getPriceWithSource() public view returns (uint256 price, bool usedFallback) {
        (bool ok, uint256 primaryPrice) = _tryFeed(primaryFeed);
        if (ok) return (primaryPrice, false);
        (bool fallbackOk, uint256 fallbackPrice) = _tryFeed(fallbackFeed);
        require(fallbackOk, "no fresh price available");
        return (fallbackPrice, true);
    }
    /// @notice Try one feed; return (false, 0) instead of reverting when
    /// the feed reverts, is stale, or returns unusable data.
    function _tryFeed(IPriceFeed feed_) internal view returns (bool ok, uint256 price) {
        if (address(feed_) == address(0)) return (false, 0);
        try feed_.latestRoundData() returns (uint80 roundId, int256 answer, uint256, uint256 updatedAt, uint80 answeredInRound) {
            if (answer <= 0 || updatedAt == 0 || updatedAt > block.timestamp) return (false, 0);
            if (block.timestamp - updatedAt > heartbeat || answeredInRound < roundId) return (false, 0);
            try feed_.decimals() returns (uint8 feedDecimals) {
                return (true, _normalize(uint256(answer), feedDecimals));
            } catch { return (false, 0); }
        } catch { return (false, 0); }
    }
    function _normalize(uint256 raw, uint8 feedDecimals) internal pure returns (uint256) {
        if (feedDecimals == 18) return raw;
        if (feedDecimals < 18) return raw * 10 ** (18 - feedDecimals);
        return raw / 10 ** (feedDecimals - 18);
    }
}
