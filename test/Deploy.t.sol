// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/Registry.sol";

contract DeployRegistryTest is Test {
    function testDeployRegistry() public {
        address operator = vm.envAddress("OPERATOR_ADDRESS");
        PairRegistry registry = new PairRegistry(operator);
        assertTrue(address(registry) != address(0));
    }
}
