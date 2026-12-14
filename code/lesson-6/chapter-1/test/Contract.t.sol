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
    MockFeed internal feed;
    PriceConsumer internal consumer;
    address internal alice = address(0xA11CE);

    function setUp() public {
        feed = new MockFeed(2000e8, 8); // 2000 with 8 decimals
        consumer = new PriceConsumer(address(feed));
    }

    function testReadsPrice() public {
        require(consumer.getPrice() == 2000e8, "raw price");
        require(consumer.getDecimals() == 8, "decimals");
    }

    function testNegativePriceReverts() public {
        feed.setAnswer(-1);
        vm.expectRevert();
        consumer.getPrice();
    }

    function testZeroPriceReverts() public {
        feed.setAnswer(0);
        vm.expectRevert();
        consumer.getPrice();
    }

    function testOnlyAdminSetsFeed() public {
        MockFeed other = new MockFeed(3000e8, 8);
        vm.startPrank(alice);
        vm.expectRevert();
        consumer.setFeed(address(other));
        vm.stopPrank();
        consumer.setFeed(address(other));
        require(consumer.getPrice() == 3000e8, "new feed price");
    }
}
