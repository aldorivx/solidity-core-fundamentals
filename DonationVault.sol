// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title DonationVault
 */
contract DonationVault {
    error DonationToLow(uint256 sent, uint256 minimalDonation);
    error UnauthorizedCaller();
    error TransactionFailed();

    address private owner;
    uint256 private constant MINIMAL_DONATION = 0.01 ether;
    mapping (address => uint256) public donationBalance;
    uint256 public totalDonation;

    constructor() {
        owner = msg.sender;
    }

    function donate() external payable {
        if(msg.value < MINIMAL_DONATION) revert DonationToLow(msg.value, MINIMAL_DONATION);

        donationBalance[msg.sender] += msg.value;
        totalDonation += msg.value;
    }

    /// @notice Withdraw all donation, only owner can execute
    function withdraw() external {
        if(msg.sender != owner) revert UnauthorizedCaller();

        uint256 contractBalance = address(this).balance;
        (bool success, ) = payable(owner).call{value: contractBalance }("");

        if(!success) revert TransactionFailed();
    }

    function getContractBalance() external view returns(uint256) {
        return address(this).balance;
    }

}