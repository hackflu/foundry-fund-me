// SPDX-License-Identifier: MIT

// Fund
// Withdraw
pragma solidity ^0.8.18;
import {Script,console} from "forge-std/Script.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundFunMe is Script{
    uint constant SEND_VALUE = 0.1 ether;
    function _fundMe(address mostRecentContracts) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentContracts)).fund{value:0.1 ether}();
        vm.stopBroadcast();
        console.log("Funded FundMe with %s", SEND_VALUE);
    }
    function run() external{
        // grab the recent contract address using the foundry-devops tools
       address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
       console.log("Funding contract at %s", mostRecentlyDeployed);
         _fundMe(mostRecentlyDeployed);
    }
}


contract WithdrawFundMe is Script {
    function withdrawFundMe(address mostRecentlyDeployed) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).withdraw();
        vm.stopBroadcast();
        console.log("Withdraw FundMe balance!");
    }
    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        withdrawFundMe(mostRecentlyDeployed);
    }
}
