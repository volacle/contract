// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";
import {PairRegistry} from "../src/Registry.sol";

contract DeployRegistryScript is Script {
    PairRegistry public registry;

    function setUp() public {}

    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);
        address operator = vm.envAddress("OPERATOR_ADDRESS");
        registry = new PairRegistry(operator);
        console.log("Deployed PairRegistry at:", address(registry));

        (bytes32 pairId, address oracleAddress) = registry.requestPair("IDRX", "IDR");
        console.log("Requested pair IDRX/IDR with Pair ID:");
        console.logBytes32(pairId);
        console.log("Oracle deployed at:", oracleAddress);
        vm.stopBroadcast();
    }
}
