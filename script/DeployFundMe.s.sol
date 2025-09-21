// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {MockV3Aggregator} from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import {HelperFunction} from "./HelperFunction.s.sol";

contract DeployFundsMe is Script {
    FundMe public s_fundMe;

    function run() external {
        HelperFunction helper = new HelperFunction();
        address priceFeed = helper.s_activeNetworkConfig();
        vm.startBroadcast();
        s_fundMe = new FundMe(priceFeed);
        vm.stopBroadcast();
    }
}
