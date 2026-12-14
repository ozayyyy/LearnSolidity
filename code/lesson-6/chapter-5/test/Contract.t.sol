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
    address internal alice = address(0xA11CE);

    function setUp() public {
        primary = new MockFeed(2000e8, 8);
        fallbackFeed = new MockFeed(2000e8, 8);
        // 1h heartbeat, 10% maximum deviation per update.
        consumer = new PriceConsumer(address(primary), address(fallbackFeed), 3600, 1000);
    }

    function testFirstPriceAccepted() public {
        require(consumer.updatePrice() == 2000e18, "first price");
        require(consumer.lastAcceptedPrice() == 2000e18, "reference set");
    }

    function testSmallMoveAccepted() public {
        consumer.updatePrice();
        primary.setAnswer(2100e8); // +5%, inside the 10% band
        require(consumer.updatePrice() == 2100e18, "small move");
    }

    function testLargeMoveRejected() public {
        consumer.updatePrice();
        primary.setAnswer(3000e8); // +50%, outside the band
        vm.expectRevert();
        consumer.updatePrice();
        require(consumer.lastAcceptedPrice() == 2000e18, "reference unchanged");
    }

    function testAdminCanResetGuard() public {
        consumer.updatePrice();
        primary.setAnswer(3000e8);
        vm.startPrank(alice);
        vm.expectRevert();
        consumer.resetDeviationGuard(0);
        vm.stopPrank();
        consumer.resetDeviationGuard(0); // genuine move: clear reference
        require(consumer.updatePrice() == 3000e18, "accepted after reset");
    }

    function testFallbackPriceAlsoGuarded() public {
        consumer.updatePrice();
        vm.warp(block.timestamp + 7200); // primary goes stale
        fallbackFeed.setAnswer(2050e8); // fresh fallback, +2.5%
        require(consumer.updatePrice() == 2050e18, "fallback within band");
    }
}
