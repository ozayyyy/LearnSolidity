// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface Vm {
    function prank(address sender) external;
    function startPrank(address sender) external;
    function stopPrank() external;
    function warp(uint256 timestamp) external;
    function expectRevert() external;
    function deal(address account, uint256 amount) external;
}

Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

import {PriceConsumer, IPriceFeed} from "../src/Contract.sol";

/// @notice Test double implementing the feed interface. Defined in the
/// test file so the lesson contract stays a single main contract.
contract MockFeed is IPriceFeed {
    int256 public answer;
    uint8 public feedDecimals;
    uint256 public updatedAt;
    uint80 public roundId = 1;
    uint80 public answeredInRound = 1;
    bool public shouldRevert;

    constructor(int256 answer_, uint8 decimals_) {
        answer = answer_;
        feedDecimals = decimals_;
        updatedAt = block.timestamp;
    }
    function setAnswer(int256 answer_) external { answer = answer_; updatedAt = block.timestamp; }
    function setDecimals(uint8 decimals_) external { feedDecimals = decimals_; }
    function setUpdatedAt(uint256 updatedAt_) external { updatedAt = updatedAt_; }
    function setRound(uint80 roundId_, uint80 answeredInRound_) external {
        roundId = roundId_; answeredInRound = answeredInRound_;
    }
    function setShouldRevert(bool value) external { shouldRevert = value; }
    function decimals() external view returns (uint8) { return feedDecimals; }
    function latestRoundData() external view returns (uint80, int256, uint256, uint256, uint80) {
        require(!shouldRevert, "mock feed reverts");
        return (roundId, answer, updatedAt, updatedAt, answeredInRound);
    }
}

contract ContractTest {
    MockFeed internal primary;
    MockFeed internal fallbackFeed;
    PriceConsumer internal consumer;

    function setUp() public {
        primary = new MockFeed(2000e8, 8);
        fallbackFeed = new MockFeed(2100e8, 8);
        consumer = new PriceConsumer(address(primary), address(fallbackFeed), 3600);
    }

    function testPrimaryUsedWhenFresh() public {
        (uint256 price, bool usedFallback) = consumer.getPriceWithSource();
        require(price == 2000e18 && !usedFallback, "primary price");
        require(consumer.getPrice() == 2000e18, "getPrice wrapper");
    }

    function testFallbackWhenPrimaryStale() public {
        vm.warp(block.timestamp + 7200); // both feeds now stale
        fallbackFeed.setAnswer(2100e8); // refresh only the fallback
        (uint256 price, bool usedFallback) = consumer.getPriceWithSource();
        require(price == 2100e18 && usedFallback, "fallback price");
    }

    function testFallbackWhenPrimaryReverts() public {
        primary.setShouldRevert(true);
        (uint256 price, bool usedFallback) = consumer.getPriceWithSource();
        require(price == 2100e18 && usedFallback, "fallback after revert");
    }

    function testRevertsWhenBothUnusable() public {
        primary.setShouldRevert(true);
        fallbackFeed.setUpdatedAt(0); // invalid timestamp
        vm.expectRevert();
        consumer.getPrice();
    }
}
