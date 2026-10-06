// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;

/**
 * @title BountyEscrow
 */
contract BountyEscrow {
    /*//////////////////////////////////////////////////////////////
                             ERRORS
    //////////////////////////////////////////////////////////////*/

    /// @notice Trow when hunter has no bounty to claim
    error NoBountyToClaim();

    /// @notice Trow when withdraw transfer failed
    error TransferFailed();

    /// @notice Trow when someone assign zero (0) bounty to hunter
    error ZeroBountyAssign();

    /// @notice Throw when no hunter address to assign bounty or try to assign this contract address as hunter address
    error InvalidHunterAddress();

    /*//////////////////////////////////////////////////////////////
                             EVENTS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Emit when someone assign a bounty to hunter
     * @param hunter hunter address
     * @param amounts bounty amounts assigned
     */
    event BountyAssigned(address indexed hunter, uint256 amounts);

    /**
     * @notice Emit when hunter claimed his bounty
     * @param hunter hunter address
     * @param amounts bounty amounts claimed
     */
    event BountyClaimed(address indexed hunter, uint256 amounts);

    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    mapping (address => uint256) public claimableBounties;

    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    function assignBounty(address _hunter) external payable {
        if(_hunter == address(0) || _hunter == address(this)) revert InvalidHunterAddress();
        if(msg.value == 0) revert ZeroBountyAssign();

        claimableBounties[_hunter] += msg.value;
        emit BountyAssigned(_hunter, msg.value);
    }

    function claimMyBounty() external {
        /// CHECKS
        uint256 claimableBounty = claimableBounties[msg.sender];
        if(claimableBounty == 0) revert NoBountyToClaim();

        /// EFFECTS
        claimableBounties[msg.sender] = 0;
        emit BountyClaimed(msg.sender, claimableBounty);

        /// INTERACTIONS
        (bool success, ) = payable(msg.sender).call{value: claimableBounty}("");
        if(!success) revert TransferFailed();
    }
}