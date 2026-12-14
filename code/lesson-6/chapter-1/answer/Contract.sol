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
    event FeedUpdated(address indexed newFeed);

    constructor(address feed_) {
        require(feed_ != address(0), "feed is zero address");
        feed = IPriceFeed(feed_);
        admin = msg.sender;
    }

    function setFeed(address feed_) external {
        require(msg.sender == admin, "only admin");
        require(feed_ != address(0), "feed is zero address");
        feed = IPriceFeed(feed_);
        emit FeedUpdated(feed_);
    }

    /// @notice Latest raw answer from the feed. Decimals are NOT yet
    /// normalised - that is the next chapter.
    function getPrice() public view returns (uint256) {
        (, int256 answer, , , ) = feed.latestRoundData();
        require(answer > 0, "invalid price");
        return uint256(answer);
    }

    function getDecimals() public view returns (uint8) {
        return feed.decimals();
    }
}
