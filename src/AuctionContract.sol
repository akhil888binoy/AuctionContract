// SPDX-License-Identifier: MIT
pragma solidity ^0.8.10;



contract AuctionContract{
    address seller;
    mapping (address => uint256) public  bids;
    mapping( bytes32 => address) itemowner;
    bytes32 itemHash;
    uint256 public highestBid;
    address public highestBidder;
    bool public ended;
    uint256 endTime;

    event BidPlaced(address indexed bidder , uint256 amount);
    event AuctionEnded(address indexed winner , uint256 amount);
    event FundsWithdrawn (address indexed bidder , uint256 amount);

    constructor( address _seller , uint256 _duration , string memory _itemname )  {
        seller = _seller;
        endTime = block.timestamp + _duration;
        itemHash = keccak256(abi.encodePacked(_itemname));
    }

    modifier onlySeller {
        require(msg.sender == seller , "only seller can call this");
        _;
    }


    function placeBid() external payable {
        require(block.timestamp < endTime , "Auction Ended");
        require( msg.value > highestBid , "Bid too low");
        uint refundAmount = bids[msg.sender];
        bids[msg.sender] = msg.value;
        highestBid = msg.value;
        highestBidder = msg.sender;
        if (refundAmount > 0){
            payable(msg.sender).transfer(refundAmount);
        }
        emit BidPlaced(msg.sender , msg.value);
    }

    function withdrawFund() external {
        require(block.timestamp > endTime , "Auction Not Ended");
        require( bids[msg.sender] > 0 , "No Active bids");
        uint256 refundAmount = bids[msg.sender];
        bids[msg.sender]=0;
        payable(msg.sender).transfer(refundAmount);
        emit FundsWithdrawn(msg.sender , refundAmount);
    }

    function endAuction() external onlySeller{
        require(block.timestamp >= endTime , "Auction not yet ended");
        require(!ended , "Already ended");
        ended = true;
        itemowner[itemHash]= highestBidder;
        payable(seller).transfer(highestBid);
        emit AuctionEnded(highestBidder , highestBid);
    }

}