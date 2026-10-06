// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

library ArrayUtils {
    error InvalidAddress();
    error EmptyArray();

    function contains(address[] memory array, address target) internal pure returns(bool) {
        if(array.length == 0) revert EmptyArray();
        if(target == address(0)) revert InvalidAddress();

        for(uint256 i = 0; i < array.length; i++) {
            if(array[i] == target) return true;
        }

        return false;
    }
}