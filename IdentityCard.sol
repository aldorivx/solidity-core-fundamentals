// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

/**
 * @title IdentityCard
 * @dev Store & retrieve identity in a variable
 * @dev Check age is adult or not
 * @dev Calculate age in month
 */
contract IdentityCard {
    string private name;
    uint256 private age;

    address public owner;

    constructor() {
        owner = msg.sender;
    }

    function setIdentity(string memory  _name, uint256 _age) public {
        name = _name;
        age = _age;
    }

    function isAdult() public view returns(bool) {
        if(age > 18) {
        return true;
            
        } else {
            return false;
        }
    }

    function calculateAgeInMonth(uint256 _age) public pure returns(uint256) {
        return _age * 12;
    }
}