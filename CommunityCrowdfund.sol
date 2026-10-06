// SPDX-License-Identifier: GPL-3.0
pragma solidity >=0.8.2 <0.9.0;

/**
 * @title CommunityCrowdfund
 */
contract CommunityCrowdfund {
    /*//////////////////////////////////////////////////////////////
                             ERRORS
    //////////////////////////////////////////////////////////////*/
    error CampaignStillActive();
    error CampaignEnded();
    error GoalNotReached();
    error GoalAlreadyReached();
    error AlreadyClaimed();
    error ZeroPledge();
    error ZeroFundingGoal();
    error DeadlineTooShort();
    error NoBalance();
    error Unauthorized();
    error TransferFailed();

    /*//////////////////////////////////////////////////////////////
                             EVENTS
    //////////////////////////////////////////////////////////////*/
    event Pledged(address indexed donor, uint256 amount);
    event FundsWithdrawn(address indexed recipient, uint256 amount);
    event Refunded(address indexed donor, uint256 amount);

    /*//////////////////////////////////////////////////////////////
                             STATE VARIABLES
    //////////////////////////////////////////////////////////////*/
    address public immutable organizer;
    uint256 public immutable fundingGoal;
    uint256 public immutable deadline;
    uint256 public totalPledge;
    
    mapping (address => uint256) public pledgedAmounts;

    bool public fundsClaimed;

    /*//////////////////////////////////////////////////////////////
                             FUNCTIONS
    //////////////////////////////////////////////////////////////*/
    constructor(uint256 _fundingGoal, uint256 _deadline) {
        if(_fundingGoal == 0) revert ZeroFundingGoal();
        if(_deadline <= (block.timestamp + 1 days)) revert DeadlineTooShort();

        organizer = msg.sender;
        fundingGoal = _fundingGoal;
        deadline = _deadline;
    }

    function pledge() external payable {
        if(block.timestamp >= deadline) revert CampaignEnded();
        if(msg.value == 0) revert ZeroPledge();

        pledgedAmounts[msg.sender] += msg.value;
        totalPledge += msg.value;

        emit Pledged(msg.sender, msg.value);
    }

    function claimFunds() external onlyOrganizer {
        /// CHECKS
        if(fundsClaimed) revert AlreadyClaimed();
        if(block.timestamp <= deadline) revert CampaignStillActive();
        if(totalPledge < fundingGoal) revert GoalNotReached();

        /// EFFECTS
        fundsClaimed = true;
        emit FundsWithdrawn(msg.sender, totalPledge);

        /// INTERACTIONS
        (bool success, ) = payable(msg.sender).call{value: totalPledge}("");
        if(!success) revert TransferFailed();
    }

    function refund() external {
        /// CHECKS
        if(block.timestamp <= deadline) revert CampaignStillActive();
        if(totalPledge >= fundingGoal) revert GoalAlreadyReached();
        uint256 donorBalance = pledgedAmounts[msg.sender];
        if(donorBalance == 0) revert NoBalance();


        /// EFFECTS
        pledgedAmounts[msg.sender] = 0;
        emit Refunded(msg.sender, donorBalance);

        /// INTERACTIONS
        (bool success,) = payable(msg.sender).call{value: donorBalance}("");
        if(!success) revert TransferFailed();
    }

    /*//////////////////////////////////////////////////////////////
                             MODIFIERS
    //////////////////////////////////////////////////////////////*/
    modifier onlyOrganizer() {
        if(msg.sender != organizer) revert Unauthorized();

        _;
    }
}