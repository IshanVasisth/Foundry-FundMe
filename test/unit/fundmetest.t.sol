//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {Deployfundme} from "../../script/Deployfundme.s.sol";

contract Fundmetest is Test {
    FundMe public fundMeeg;
    address alice = makeAddr("alice");
    uint256 STARTING_BALANCE = 10 ether;
    uint256 SEND_BALANCE = 1 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        //fundMeeg = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        Deployfundme deployfundmeeg = new Deployfundme();
        fundMeeg = deployfundmeeg.run();
        vm.deal(alice, STARTING_BALANCE);
    }

    modifier funded() {
        vm.prank(alice);
        fundMeeg.fund{value: SEND_BALANCE}();
        assert(address(fundMeeg).balance > 0);
        _;
    }

    function testMinimumUSDIsFive() public view {
        uint256 minimumUSD = fundMeeg.MINIMUM_USD();
        assertEq(minimumUSD, 5e18);
    }

    function testOwnerIsMsgSender() public view {
        console.log(fundMeeg.I_OWNER());
        console.log(address(this));
        assertEq(fundMeeg.I_OWNER(), msg.sender);
    }

    function testPriceFeedIsAccurate() public view {
        uint256 version = fundMeeg.getVersion();
        assertEq(version, 4);
    }

    function testFundFailsWithoutEnoughETH() public {
        vm.expectRevert();
        fundMeeg.fund();
    }

    function testFundUpdatesFundDataStructure() public funded {
        uint256 AmtFunded = fundMeeg.getAddressToAmountFunded(alice);
        assertEq(AmtFunded, SEND_BALANCE);
    }

    function testAddsFunderToListOfFunders() public funded {
        address lastFunder = fundMeeg.getFunder(0);
        assertEq(lastFunder, alice);
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.startPrank(alice);
        vm.expectRevert();
        fundMeeg.withdraw();
        vm.stopPrank();
    }

    function testWithdrawFromSingleFunder() public funded {
        uint256 startingFundMeBalance = address(fundMeeg).balance;
        uint256 startingOwnerBalance = fundMeeg.I_OWNER().balance;
        vm.txGasPrice(GAS_PRICE);
        uint256 gasStart = gasleft();

        vm.prank(fundMeeg.I_OWNER());
        fundMeeg.withdraw();

        uint256 gasEnd = gasleft();
        uint256 gasUsed = (gasStart - gasEnd) * tx.gasprice;
        console.log("Withdraw consumed: %d gas", gasUsed);

        assert(address(fundMeeg).balance == 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            fundMeeg.I_OWNER().balance
        );
    }

    function testWithdrawFromMultipleFunder() public funded {
        uint160 numberOfFunders = 10;
        uint160 startingIndex = 1;

        for (
            uint160 i = startingIndex;
            i < numberOfFunders + startingIndex;
            i++
        ) {
            hoax(address(i), STARTING_BALANCE);
            fundMeeg.fund{value: SEND_BALANCE}();
        }

        uint256 startingFundMeBalance = address(fundMeeg).balance;
        uint256 startingOwnerBalance = fundMeeg.I_OWNER().balance;

        vm.prank(fundMeeg.I_OWNER());
        fundMeeg.withdraw();

        assert(address(fundMeeg).balance == 0);
        assert(
            startingFundMeBalance + startingOwnerBalance ==
                fundMeeg.getOwner().balance
        );
        assert(
            (numberOfFunders + 1) * SEND_BALANCE ==
                fundMeeg.getOwner().balance - startingOwnerBalance
        );
        uint256 endingOwnerBalance = fundMeeg.I_OWNER().balance;

        assert(address(fundMeeg).balance == 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testPrintStorageData() public view {
        for (uint256 i = 0; i < 3; i++) {
            bytes32 value = vm.load(address(fundMeeg), bytes32(i));
            console.log("Value at location", i, ":");
            console.logBytes32(value);
        }
        console.log("PriceFeed address:", address(fundMeeg.getPriceFeed()));
    }

    function testcheapertWithdrawFromMultipleFunder() public funded {
        uint160 numberOfFunders = 10;
        uint160 startingIndex = 1;

        for (
            uint160 i = startingIndex;
            i < numberOfFunders + startingIndex;
            i++
        ) {
            hoax(address(i), STARTING_BALANCE);
            fundMeeg.fund{value: SEND_BALANCE}();
        }

        uint256 startingFundMeBalance = address(fundMeeg).balance;
        uint256 startingOwnerBalance = fundMeeg.I_OWNER().balance;

        vm.prank(fundMeeg.I_OWNER());
        fundMeeg.cheaperWithdraw();

        assert(address(fundMeeg).balance == 0);
        assert(
            startingFundMeBalance + startingOwnerBalance ==
                fundMeeg.getOwner().balance
        );
        assert(
            (numberOfFunders + 1) * SEND_BALANCE ==
                fundMeeg.getOwner().balance - startingOwnerBalance
        );
        uint256 endingOwnerBalance = fundMeeg.I_OWNER().balance;

        assert(address(fundMeeg).balance == 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }
}
