// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {MockV3Aggregator} from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";

contract HelperFunction {
    struct NetworkConfig {
        address priceFeed;
    }

    NetworkConfig public s_activeNetworkConfig;
    MockV3Aggregator public s_mockV3Aggregator;
    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_ANSWER = 2000e8;

    constructor() {
        if (block.chainid == 11155111) {
            s_activeNetworkConfig = getSepoliaEthConfig();
        } else {
            s_activeNetworkConfig = getAnvilnetworkConfig();
        }
    }

    function getSepoliaEthConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory sepoliaConfig = NetworkConfig({priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306});
        return sepoliaConfig;
    }

    function getAnvilnetworkConfig() public returns (NetworkConfig memory) {
        s_mockV3Aggregator = new MockV3Aggregator(DECIMALS, INITIAL_ANSWER);
        NetworkConfig memory anvilConfig = NetworkConfig({priceFeed: address(s_mockV3Aggregator)});
        return anvilConfig;
    }
}
