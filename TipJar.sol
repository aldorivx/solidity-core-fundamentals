// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title TipJar
 */
contract TipJar {
    error TipCannotZero();
    error WithdrawFailed();
    error UnauthorizedCaller();

    address private owner;

    mapping (address => uint256) public tipSent;
    uint256 public totalTip;

    constructor() {
        owner = msg.sender;
    }
    
    /// @notice Tip any amount unless zero
    function tip() external payable {
        if(msg.value == 0) revert TipCannotZero();

        tipSent[msg.sender] += msg.value;
        totalTip += msg.value;
    }

    /// @notice Transfer all tip to owner address
    function withdraw() external {
        if(msg.sender != owner) revert UnauthorizedCaller();

        uint256 contractBalance = address(this).balance;
        (bool success, ) = payable(owner).call{value: contractBalance}("");

        if(!success) revert WithdrawFailed();
    }

    /// @notice Get tatal tips cumulated
    function getTipsTotal() external view returns(uint256) {
        return address(this).balance;
    }
}