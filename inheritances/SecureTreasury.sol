// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;

/**
 * @title SecureTreasury
 */
import "./Ownable.sol";

contract SecureTreasury is Ownable {
    /*//////////////////////////////////////////////////////////////
                             ERRORS
    //////////////////////////////////////////////////////////////*/
    error TransferFailed();
    error ZeroDeposit();
    error ZeroBalance();

    /*//////////////////////////////////////////////////////////////
                             EVENTS
    //////////////////////////////////////////////////////////////*/
    event TreasuryDeposited(address indexed depositor, uint256 amount);
    event VaultDrained(address indexed account, uint256 amount);

    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    uint256 public totalVaultValue;

    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function deposit() external payable {
        if(msg.value == 0) revert ZeroDeposit();

        totalVaultValue += msg.value;
        emit TreasuryDeposited(msg.sender, msg.value);
    }

    function transferOwnership(address _newOwner) public override {
        super.transferOwnership(_newOwner);
    }

    function emergencyDrain() external onlyOwner {
        uint256 amountToDrain = address(this).balance;
        if(totalVaultValue == 0) revert ZeroBalance();

        totalVaultValue = 0;
        emit VaultDrained(msg.sender, amountToDrain);

        (bool success,) = payable(owner()).call{value: amountToDrain}("");
        if(!success) revert TransferFailed();
    }
}