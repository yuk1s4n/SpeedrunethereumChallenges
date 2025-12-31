// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./ExampleExternalContract.sol";

contract Staker {
    ExampleExternalContract public exampleExternalContract;

    mapping(address => uint256) public balances;

    // Threshold for execution
    uint256 public constant threshold = 1 ether;

    // Deadline for staking
    uint256 public deadline = block.timestamp + 72 hours;

    // Flag to track if it is allowed to withdraw the fund
    bool public openForWithdraw = false;
    bool public isExecuted = false;

    // Events
    event Stake(address indexed sender, uint256 amount);

    // Constructor
    constructor(address exampleExternalContractAddress) 
    {
        exampleExternalContract = ExampleExternalContract(exampleExternalContractAddress);
    }

    // Modifiers
    
    // Modifier to check if the external contract is completed or not
    modifier isExternalContractCompleted()
    {
        bool completed = exampleExternalContract.completed();
        require(!completed, "External contract already completed");
        _;
    }

    // Modifier for deadline
    modifier checkDeadlinePassed(bool isDeadlineExpirationRequired)
    {
        // isDeadlineExpirationRequired = false, the function executes if Deadine has NOT expired
        // ...  = true, the function executes if Deadine has expired
        uint256 timeRemains = timeLeft();
        if (isDeadlineExpirationRequired)
        {
            require(timeRemains == 0, "Function cannot execute as the deadline has NOT expired yet");
        }
        else
        {
            require(timeRemains > 0, "Function cannot execute as the deadline has already expired");
        }
        _;
    }

    // Collect funds in a payable `stake()` function and track individual `balances` with a mapping:
    // (Make sure to add a `Stake(address,uint256)` event and emit it for the frontend `All Stakings` tab to display)
    function stake() public payable isExternalContractCompleted checkDeadlinePassed(false)
    {
        require(msg.value > 0, "Amount to stake must be more than 0");
        balances[msg.sender] += msg.value;
        emit Stake(msg.sender, msg.value);
    }


    // After some `deadline` allow anyone to call an `execute()` function
    // If the deadline has passed and the threshold is met, it should call `exampleExternalContract.complete{value: address(this).balance}()`
    function execute() public isExternalContractCompleted checkDeadlinePassed(true) 
    {
        require(!isExecuted, "The transaction is alreay executed");
        isExecuted = true;

        if (address(this).balance > threshold)
        {
            exampleExternalContract.complete{value: address(this).balance}();
        }
        else if (address(this).balance < threshold)
        {
            openForWithdraw = true;
        }
    }

    // If the `threshold` was not met, allow everyone to call a `withdraw()` function to withdraw their balance
    function withdraw() public isExternalContractCompleted checkDeadlinePassed(true) 
    {
        require(openForWithdraw == true, "User is not allowed to withdraw the fund at this point");

        uint256 requesterBalance = balances[msg.sender];
        require(requesterBalance > 0, "Usesr has no fund to with draw");

        balances[msg.sender] = 0;

        (bool isSucceeded, ) = payable(msg.sender).call{value: requesterBalance}(""); 
        require(isSucceeded, "Withdrawal failed");
    }

    // Add a `timeLeft()` view function that returns the time left before the deadline for the frontend
    function timeLeft() public view returns (uint256)
    {
        if (block.timestamp >= deadline)
        {
            return 0;
        }
        return deadline - block.timestamp;
    }

    // Add the `receive()` special function that receives eth and calls stake()
    receive() external payable
    {
        stake();
    }
}
