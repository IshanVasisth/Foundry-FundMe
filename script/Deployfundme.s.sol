// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract Deployfundme is Script {
    function run() external returns (FundMe) {
        HelperConfig helperConfig = new HelperConfig();
        address priceFeed = helperConfig.getActiveNetworkConfig();

        vm.startBroadcast();
        FundMe Fundmeeg = new FundMe(priceFeed);
        vm.stopBroadcast();
        return Fundmeeg;
    }
}
