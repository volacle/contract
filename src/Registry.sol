// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {Oracle} from "./Oracle.sol";

contract PairRegistry {
    address public operator;

    struct PairInfo {
        string base;
        string quote;
        address oracle;
        address creator;
        bool isActive;
    }

    mapping(bytes32 => PairInfo) public pairs;
    mapping(bytes32 => address[]) public subscribers;

    event PairRequested(bytes32 pairId, string base, string quote, address requester);

    constructor(address _operator) {
        operator = _operator;
    }

    function requestPair(string memory base, string memory quote)
        external
        returns (bytes32 pairId, address oracleAddr)
    {
        pairId = keccak256(abi.encodePacked(base, quote));
        require(pairs[pairId].oracle == address(0), "Pair exists");

        oracleAddr = address(new Oracle(base, quote, address(this), operator));
        pairs[pairId] = PairInfo({base: base, quote: quote, oracle: oracleAddr, creator: msg.sender, isActive: true});

        emit PairRequested(pairId, base, quote, msg.sender);
    }
}
