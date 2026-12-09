// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {FilForgeTestToken} from "../src/FilForgeTestToken.sol";

contract Deploy is Script {
    function run() external returns (FilForgeTestToken token) {
        vm.startBroadcast();
        token = new FilForgeTestToken();
        vm.stopBroadcast();
        console.log("FilForgeTestToken deployed at", address(token));
    }
}
