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
    address public admin; uint256 public heartbeat;
    uint256 public maxDeviationBps; uint256 public lastAcceptedPrice;
    event FeedsUpdated(address indexed primary, address indexed fallbackFeed);
    event PriceAccepted(uint256 price);
    constructor(address primary_, address fallback_, uint256 heartbeat_, uint256 maxDeviationBps_) {
        require(primary_ != address(0) && heartbeat_ > 0, "bad config");
        require(maxDeviationBps_ > 0 && maxDeviationBps_ <= 10_000, "bad deviation");
        primaryFeed = IPriceFeed(primary_); fallbackFeed = IPriceFeed(fallback_);
        admin = msg.sender; heartbeat = heartbeat_; maxDeviationBps = maxDeviationBps_;
    }
    function setFeeds(address primary_, address fallback_) external {
        require(msg.sender == admin && primary_ != address(0), "only admin / zero primary");
        primaryFeed = IPriceFeed(primary_); fallbackFeed = IPriceFeed(fallback_);
        emit FeedsUpdated(primary_, fallback_);
    }
    function getPrice() public view returns (uint256) { (uint256 price, ) = getPriceWithSource(); return price; }
    function getPriceWithSource() public view returns (uint256 price, bool usedFallback) {
        (bool ok, uint256 primaryPrice) = _tryFeed(primaryFeed);
        if (ok) return (primaryPrice, false);
        (bool fallbackOk, uint256 fallbackPrice) = _tryFeed(fallbackFeed);
        require(fallbackOk, "no fresh price available");
        return (fallbackPrice, true);
    }
    function updatePrice() external returns (uint256) {
        // TODO: read via getPriceWithSource; if lastAcceptedPrice is set,
        // require the move to be within maxDeviationBps basis points of it;
        // then store and emit the accepted price.
        revert("TODO");
    }
    function resetDeviationGuard(uint256 newReference) external {
        // TODO: admin only; set lastAcceptedPrice to newReference.
        revert("TODO");
    }
    function setMaxDeviationBps(uint256 bps) external {
        // TODO: admin only; require 0 < bps <= 10_000.
        revert("TODO");
    }
    /// @notice Try one feed; (false, 0) instead of reverting on failure.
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
