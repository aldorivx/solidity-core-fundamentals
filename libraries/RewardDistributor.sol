// SPDX-License-Identifier: MIT

pragma solidity ^0.8.20;

import "./MathUtils.sol";

contract RewardDistributor {
    using MathUtils for uint256;

    event RewardCaculated(address indexed user, uint256 originalAmount, uint256 reward);

    uint256 public constant REWARD_RATE_BPS = 750;

    function calculateUserReward(uint256 principal) external pure returns(uint256) {
        return principal.applyBasisPoints(REWARD_RATE_BPS);
    }

    function compareRewards(uint256 rewardA, uint256 rewardB) external pure returns(uint256) {
        return rewardA.max(rewardB);
    }

}

