// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title SimpleStorage
 * @dev Store & retrieve value in a variable
 */
contract SimpleStorage {

    /// @notice Just a number you store
    uint256 private favoriteNumber;
    /**
     * @notice Contract owner address 
     * @dev Deployer address is become owner via constructor msg.sender 
    */
    address public owner;

    /// @dev The first function that will be execute when contract deploy 
    constructor() {
        owner = msg.sender;
    }

    /// @notice Save a number
    function store(uint256 newNumber) public {
        favoriteNumber = newNumber;
    }

    /// @notice Retrieve a number saved
    function retrieve() public view returns(uint256) {
        return favoriteNumber;
    }

    /// @notice Add two number and return a result
    function addNumbers(uint256 firstNumber, uint256 secondNumber) public pure returns(uint256) {
        return firstNumber + secondNumber;
    } 
}