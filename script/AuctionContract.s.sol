// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;

import {Script, console} from "forge-std/Script.sol";
import {AuctionContract} from "../src/AuctionContract.sol";


contract AuctionContractScript is Script{
    
    AuctionContract public auctioncontract;
    function setUp() public {}
    function run() public {
        address deployer = vm.envAddress("DEPLOYER"); 
        vm.startBroadcast(deployer);
        auctioncontract = new AuctionContract(deployer, 3, "Cooker");
        vm.stopBroadcast();
    }
}
