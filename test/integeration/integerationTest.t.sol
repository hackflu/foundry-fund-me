// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;
import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
// import {MockV3Aggregator} from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import {DeployFundsMe} from "../../script/DeployFundMe.s.sol";
import {FundFunMe} from "../../script/Interactions.s.sol";

contract IntegerationTest is Test {
    FundMe fundMe;
    DeployFundsMe deployer;
    address USER = makeAddr("user");
    uint256 constant GAS_PRICE = 1;
    uint256 constant STARTING_USER_BALANCE = 10 ether;

    function setUp() external {
        deployer = new DeployFundsMe();
        deployer.run();
        fundMe = deployer.s_fundMe();
        vm.deal(USER, STARTING_USER_BALANCE);
        console.log("User balance : %s" , USER.balance);
    }

    function testUserCanFund() public {
        vm.prank(USER);
        FundFunMe funder = new FundFunMe();
        funder._fundMe(address(fundMe));
        assertEq(fundMe.getAddressToAmountFunded(USER), 0.1 ether);
    }
}
