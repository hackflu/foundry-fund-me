// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;
import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
// import {MockV3Aggregator} from "@chainlink/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import {DeployFundsMe} from "../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;

    // MockV3Aggregator public mockV3Aggregator;
    DeployFundsMe deployer;
    address USER = makeAddr("user");
    uint256 constant GAS_PRICE = 1;
    function setUp() external {
        // mockV3Aggregator = new MockV3Aggregator(DECIMALS, INITIAL_ANSWER);
        deployer = new DeployFundsMe();
        deployer.run();
        // fundMe = new FundMe(address(mockV3Aggregator));
        fundMe = deployer.s_fundMe();
    }

    function testMinniumDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view {
        console.log("Owner %s", fundMe.getOwner());
        console.log("msg.sender  : %s", msg.sender);
        console.log("contract address : %s", address(this));
        assertEq(fundMe.getOwner(), address(msg.sender));
    }

    function _fundAddress(address _addr) internal {
        vm.deal(_addr, 10 ether);
        fundMe.fund{value: 1 ether}();
    }

    function testFundUpdatesFundedDataStructure() public {
        address user1 = address(1);
        vm.prank(user1);
        _fundAddress(user1);
        console.log(
            "fundMe.addressToAmountFunded(address(1)) : %s",
            fundMe.getAddressToAmountFunded(address(1))
        );
        console.log(
            "msg.sender balance: %s",
            fundMe.getAddressToAmountFunded(msg.sender)
        );
        console.log(
            "contract address balance: %s",
            fundMe.getAddressToAmountFunded(address(this))
        );
        assertEq(fundMe.getAddressToAmountFunded(address(user1)), 1 ether);
    }

    function testPriceFeedVersionIsAccurate() public view {
        uint256 version = fundMe.getVersion();
        console.log("version : %s", version);
        assertEq(version, fundMe.getVersion());
    }

    function testFundFailWithoutEnoughEth() public {
        vm.expectRevert();
        fundMe.fund();
    }

    function testFundUpdatesFundedDataStructureAnotherWay() public {
        vm.prank(USER);
        vm.deal(USER, 1 ether);
        fundMe.fund{value: 1 ether}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, 1 ether);
    }

    function testWithDrawFunctionWithNoOwner() public {
        vm.startPrank(USER);
        vm.deal(USER, 1 ether);
        console.log("user : %s", USER.balance);
        fundMe.fund{value: 1 ether}();
        assertEq(fundMe.getAddressToAmountFunded(USER), 1 ether);
        vm.expectRevert();
        fundMe.withdraw();
        vm.stopPrank();
    }

    function testWithDrawFunctionWithSingleFunder() public {
        //Act
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;
        console.log("startingOwnerBalance : %s", startingOwnerBalance);
        console.log("startingFundMeBalance : %s", startingFundMeBalance);
        
        // Arrange
        vm.txGasPrice(GAS_PRICE);
        uint256 gasStart = gasleft();
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();
        uint256 gasEnd = gasleft();
        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        console.log("gasUsed : %s", gasUsed);
        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        console.log("endingOwnerBalance : %s", endingOwnerBalance);
        console.log("endingFundMeBalance : %s", endingFundMeBalance);
        assertEq(endingFundMeBalance, 0);
        assertEq(startingOwnerBalance + startingFundMeBalance, endingOwnerBalance);
    }

    function testWithDrawFromMultipleFunders() public{
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        for(uint160 i = startingFunderIndex; i < numberOfFunders;++i){
            address funder = address(i);
            vm.deal(funder, 1 ether);
            vm.prank(funder);
            fundMe.fund{value: 1 ether}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;
        console.log("startingOwnerBalance : %s", startingOwnerBalance);
        console.log("startingFundMeBalance : %s", startingFundMeBalance);
        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        assertEq(address(fundMe).balance , 0);
        assertEq(startingOwnerBalance + startingFundMeBalance, fundMe.getOwner().balance);
    }
}
