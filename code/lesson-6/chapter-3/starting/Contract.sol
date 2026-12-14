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
    IPriceFeed public feed;
    address public admin;
    uint256 public heartbeat; // max acceptable price age, seconds
    event FeedUpdated(address indexed newFeed);

    constructor(address feed_, uint256 heartbeat_) {
        require(feed_ != address(0), "feed is zero address");
        require(heartbeat_ > 0, "heartbeat is zero");
        feed = IPriceFeed(feed_);
        admin = msg.sender;
        heartbeat = heartbeat_;
    }

    function setFeed(address feed_) external {
        require(msg.sender == admin, "only admin");
        require(feed_ != address(0), "feed is zero address");
        feed = IPriceFeed(feed_);
        emit FeedUpdated(feed_);
    }

    function getPrice() public view returns (uint256) {
        // TODO: read round data; require a positive answer, a sane
        // updatedAt (non-zero, not in the future), an age of at most
        // `heartbeat`, and answeredInRound >= roundId. Then normalise.
        revert("TODO");
    }

    function _normalize(uint256 raw, uint8 feedDecimals) internal pure returns (uint256) {
        if (feedDecimals == 18) return raw;
        if (feedDecimals < 18) return raw * 10 ** (18 - feedDecimals);
        return raw / 10 ** (feedDecimals - 18);
    }

    function getDecimals() public view returns (uint8) {
        return feed.decimals();
    }
}
