// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external returns(uint256);
}

contract TokenDonationBox {
    error ZeroDonationAmount();
    error TokenTransferFailed();
    error EmptyDonationBalance();
    error Unauthorized();

    event Donated(address indexed donatur, uint256 amount);
    event Withdrawn(address indexed donationOwner, uint256 amount);
    
    IERC20 public immutable acceptedToken;
    address public immutable owner;

    mapping (address => uint256) donations;
    uint256 public totalDonation;

    constructor(address _tokenAddress) {
        owner = msg.sender;
        acceptedToken = IERC20(_tokenAddress);
    }

    function donateToken(uint256 _amount) external {
        if(_amount == 0) revert ZeroDonationAmount();

        donations[msg.sender] += _amount;
        totalDonation += _amount;
        emit Donated(msg.sender, _amount);

        bool success = acceptedToken.transferFrom(msg.sender, address(this), _amount);
        if(!success) revert TokenTransferFailed();
    }

    function withdrawAllDonation() external  onlyOwner {
        uint256 withdrawAmount = totalDonation;
        if(withdrawAmount == 0) revert EmptyDonationBalance();

        totalDonation = 0;
        emit Withdrawn(msg.sender, withdrawAmount);

        bool success = acceptedToken.transfer(msg.sender, withdrawAmount);
        if(!success) revert TokenTransferFailed();
    }

    function getDonationAmount(address _donatur) external view returns(uint256) {
        return donations[_donatur];
    }

    modifier onlyOwner {
        if(msg.sender != owner) revert Unauthorized();
        _;
    }
}