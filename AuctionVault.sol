// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title AuctionVault
 */
contract AuctionVault {
    error UnauthorizedCaller();
    error AuctionHasEnded();
    error BidToLow(uint256 sent, uint256 currentHighest);

    /// @dev Emit BidPlaced event for dApp frontend listener
    event BidPlaced(address indexed bidder, uint256 indexed bidAmount, uint256 indexed timestamp);
    event AuctionClosed(address winner, uint256 winningBid);

    address public immutable owner;

    address public highestBidder;
    uint256 public highestBid;
    bool public auctionIsEnded;

    constructor() {
        owner = msg.sender;
    }

    function bid() external payable onlyOpenAuction {
        if(msg.value < highestBid) revert BidToLow(msg.value, highestBid);
        highestBid = msg.value;
        highestBidder = msg.sender;

        emit BidPlaced(msg.sender, msg.value, block.timestamp);
    }

    function closeAuction() external onlyOpenAuction onlyOwner {
        auctionIsEnded = true;
        emit AuctionClosed(highestBidder, highestBid);
    }

    modifier onlyOpenAuction {
        if(auctionIsEnded) revert AuctionHasEnded();
        _;
    }

    modifier onlyOwner {
        if(msg.sender != owner) revert UnauthorizedCaller();
        _;
    }

}