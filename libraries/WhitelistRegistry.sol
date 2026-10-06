// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./ArrayUtils.sol";

contract WhiteListRegistry {
    using ArrayUtils for address[];

    address[] whitelistedUser;

    function register() external {
        whitelistedUser.push(msg.sender);
    }

    function isWhiteListed(address user) external view returns(bool) {
        return whitelistedUser.contains(user);
    }
}