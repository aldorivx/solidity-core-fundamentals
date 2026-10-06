// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title BankService
 */
contract BankService {
    error InsufficientBalance(uint256 requested, uint256 balance);
    error DepositCannotZero();
    error WithdrawFailed();

    event Deposit(address account, uint256 amount);
    event Withdraw(address account, uint256 amount);

    mapping (address => uint256) public balances;

    function deposit() external payable {
        if(msg.value == 0) revert DepositCannotZero();
        balances[msg.sender] += msg.value;

        emit Deposit(msg.sender, msg.value);
    }

    /// @dev Decrease tthe balance state first to prevent re-entrancy attack
    function withdraw(uint256 _amount) external hasBalance(_amount) {
        balances[msg.sender] -= _amount;
        
        (bool success, ) = payable(msg.sender).call{value: _amount}("");
        if(!success) revert WithdrawFailed();

        emit Withdraw(msg.sender, _amount);
    }

    modifier hasBalance(uint256 withdrawAmount) {
        uint256 balance = balances[msg.sender];
        if(balance < withdrawAmount) revert InsufficientBalance(withdrawAmount, balance);

        _;
    }
}