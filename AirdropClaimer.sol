// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title AirdropClaimer
 * @dev Add 100 to address balance
 * @dev Map addresses tha already claimed
 * @dev Retrieve address balance
 */
contract AirdropClaimer {
    error AlreadyClaimed(address _address);

    mapping (address => uint256) public addressBalance;
    mapping (address => bool) public hasClaimed;

    /// @notice Get 100 in balance, only once
    function claimAirdrop() public {
        if(hasClaimed[msg.sender]) revert AlreadyClaimed(msg.sender);

        addressBalance[msg.sender] = 100;
        hasClaimed[msg.sender] = true;
    }

    /// @notice Get caller address balance
    function getMyBalance() public view returns(uint256) {
        return addressBalance[msg.sender];
    }

}