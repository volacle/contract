// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

contract Oracle {
    string public base;
    string public quote;

    address public registry;
    address public operator;

    uint256 public price;
    uint256 public lastUpdate;
    uint8 public decimals;

    event PriceUpdated(uint256 newPrice, uint256 timestamp);

    error Unauthorized();
    error StalePrice();

    constructor(string memory _base, string memory _quote, address _registry, address _operator) {
        base = _base;
        quote = _quote;
        registry = _registry;
        operator = _operator;

        decimals = 8;
    }

    function name() external view returns (string memory) {
        return string(abi.encodePacked(base, "/", quote));
    }

    function getPairInfo() external view returns (string memory, string memory, address) {
        return (base, quote, registry);
    }

    function updatePrice(uint256 newPrice) external onlyOperator {
        if (newPrice == 0) revert Unauthorized();

        price = newPrice;
        lastUpdate = block.timestamp;
        emit PriceUpdated(newPrice, block.timestamp);
    }

    function getLatestPrice() external view returns (uint256 currentPrice, uint256 timestamp) {
        require(block.timestamp - lastUpdate < 1 hours, StalePrice());

        return (price, lastUpdate);
    }

    modifier onlyOperator() {
        require(msg.sender == operator, Unauthorized());
        _;
    }
}
