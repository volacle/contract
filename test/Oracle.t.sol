// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import "forge-std/Test.sol";
import "../src/Oracle.sol";

contract OracleTest is Test {
    Oracle oracle;
    address registry = address(0x123);
    string base = "ETH";
    string quote = "USD";

    function setUp() public {
        oracle = new Oracle(base, quote, registry, address(this));
    }

    function testDecimalsIsEight() public view {
        assertEq(oracle.decimals(), 8);
    }

    function testConstructorSetsValues() public view {
        assertEq(oracle.base(), base);
        assertEq(oracle.quote(), quote);
        assertEq(oracle.registry(), registry);
        assertEq(oracle.operator(), address(this));
    }

    function testNameReturnsCorrectPair() public view {
        assertEq(oracle.name(), string(abi.encodePacked(base, "/", quote)));
    }

    function testGetPairInfoReturnsCorrectValues() public view {
        (string memory b, string memory q, address r) = oracle.getPairInfo();
        assertEq(b, base);
        assertEq(q, quote);
        assertEq(r, registry);
    }

    function testUpdatePriceWorksAndEmitsEvent() public {
        vm.expectEmit(true, true, false, true);
        emit Oracle.PriceUpdated(1000, block.timestamp);
        oracle.updatePrice(1000);
        assertEq(oracle.price(), 1000);
        assertEq(oracle.lastUpdate(), block.timestamp);
    }

    function testUpdatePriceZeroReverts() public {
        vm.expectRevert(abi.encodeWithSelector(Oracle.Unauthorized.selector));
        oracle.updatePrice(0);
    }

    function testUpdatePriceNotOperatorReverts() public {
        Oracle otherOracle = new Oracle(base, quote, registry, address(this));
        vm.prank(address(0xBEEF));
        vm.expectRevert(abi.encodeWithSelector(Oracle.Unauthorized.selector));
        otherOracle.updatePrice(1000);
    }

    function testGetLatestPriceReturnsCorrectValues() public {
        oracle.updatePrice(2000);
        (uint256 price, uint256 ts) = oracle.getLatestPrice();
        assertEq(price, 2000);
        assertEq(ts, block.timestamp);
    }

    function testGetLatestPriceStaleReverts() public {
        oracle.updatePrice(3000);
        // Advance time by more than 1 hour
        vm.warp(block.timestamp + 3601);
        vm.expectRevert(abi.encodeWithSelector(Oracle.StalePrice.selector));
        oracle.getLatestPrice();
    }
}
