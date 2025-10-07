// SPDX-License-Identifier: MIT
pragma solidity 0.8.10;
import {Test} from "forge-std/Test.sol";
import {AuctionContract} from "../src/AuctionContract.sol";

contract AuctionContractTest is Test{
    AuctionContract auctioncontract;
    address seller = vm.addr(1);
    address user = vm.addr(2);
    address user0 = vm.addr(3);
    uint256 duration = 3;
    string itemname = "Cooker";

    function setUp() public {
        auctioncontract = new AuctionContract( seller, duration , itemname);
        vm.deal(user, 100 ether);
        vm.deal( user0, 100 ether);
    }


    function testPlaceBid () public {
        vm.prank(user);
        auctioncontract.placeBid{value : 1 ether}();
        assertEq(auctioncontract.highestBidder() , user );
        assertEq(auctioncontract.highestBid(), 1 ether);
    }

    function testReplacebidding () public {
        vm.prank(user);
        auctioncontract.placeBid{value : 1 ether}();
        vm.prank(user0);
        auctioncontract.placeBid{value : 2 ether}();
        assertEq(auctioncontract.highestBidder() , user0 );
        assertEq(auctioncontract.highestBid(), 2 ether);
    }

    function testRebbidding() public {
        vm.prank(user);
        auctioncontract.placeBid{value : 1 ether}();
        vm.prank(user0);
        auctioncontract.placeBid{value : 2 ether}();
        vm.prank(user);
        auctioncontract.placeBid{value : 3 ether}();
        assertEq(auctioncontract.highestBidder() , user );
        assertEq(auctioncontract.highestBid(), 3 ether);
    }


    function testWithdrawFund() public {
        vm.prank(user);
        auctioncontract.placeBid{value : 1 ether}();
        vm.prank(user0);
        auctioncontract.placeBid{value : 2 ether}();
        vm.prank(user);
        vm.warp(block.timestamp + duration + 1);
        auctioncontract.withdrawFund();
        assertEq(auctioncontract.bids(user) , 0 );
    }

    function testendAuction() public {
        vm.prank(seller);
        vm.warp(block.timestamp + duration + 1);
        auctioncontract.endAuction();
        assertEq(auctioncontract.ended(), true);

    }
}

