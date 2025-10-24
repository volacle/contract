// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import "forge-std/Test.sol";
import "../src/Registry.sol";

contract PairRegistryTest is Test {
    PairRegistry registry;
    string base = "ETH";
    string quote = "USD";

    function setUp() public {
        registry = new PairRegistry(address(this));
    }

    function testRequestPairCreatesPairAndEmitsEvent() public {
        bytes32 pairId = keccak256(abi.encodePacked(base, quote));
        vm.expectEmit(true, true, true, false);
        emit PairRegistry.PairRequested(pairId, base, quote, address(this));

        (bytes32 returnedId,) = registry.requestPair(base, quote);
        assertEq(returnedId, pairId);

        (string memory b, string memory q, address oracle, address creator, bool isActive) = registry.pairs(pairId);

        assertEq(b, base);
        assertEq(q, quote);
        assertEq(creator, address(this));
        assertEq(isActive, true);
        assertTrue(oracle != address(0));
    }

    function testRequestPairDuplicateReverts() public {
        registry.requestPair(base, quote);
        vm.expectRevert("Pair exists");
        registry.requestPair(base, quote);
    }
}
