// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./ExampleExternalContract.sol";

contract Staker {
    ExampleExternalContract public exampleExternalContract;

    constructor(address exampleExternalContractAddress) {
        exampleExternalContract = ExampleExternalContract(exampleExternalContractAddress);
    }

    //NOTE: Check point 1
    mapping(address => uint256) public balances;
    uint256 public constant threshold = 1 ether;

    // Collect funds in a payable `stake()` function and track individual `balances` with a mapping:
    // (Make sure to add a `Stake(address,uint256)` event and emit it for the frontend `All Stakings` tab to display)
    event Stake(address indexed staker, uint256 amount);

    function stake() public payable notCompleted {
        require(block.timestamp < deadline, "Staking period is over!");
        balances[msg.sender] += msg.value;
        emit Stake(msg.sender, msg.value);
    }

    // After some `deadline` allow anyone to call an `execute()` function
    // If the deadline has passed and the threshold is met, it should call `exampleExternalContract.complete{value: address(this).balance}()`

    //NOTE: checkpoint 2
    // If the `threshold` was not met, allow everyone to call a `withdraw()` function to withdraw their balance
    uint256 public deadline = block.timestamp + 72 hours;
    bool openForWithdraw = false;
    function execute() public notCompleted {
        require(block.timestamp >= deadline, "Deadline has not passed yet");

        if (address(this).balance >= threshold) {
            exampleExternalContract.complete{ value: address(this).balance }();
        } else {
            openForWithdraw = true;
        }
    }

    function withdraw() public notCompleted {
        //Checks
        require(openForWithdraw, "Not open for withdraw");
        uint256 amount = balances[msg.sender];
        require(amount > 0, "Nothing to withdraw");

        //Effects
        balances[msg.sender] = 0;
        //Interactions

        (bool sent, ) = msg.sender.call{ value: amount }("");
        require(sent, "Failed to send ETH");
    }

    // Add a `timeLeft()` view function that returns the time left before the deadline for the frontend
    function timeLeft() public view returns (uint256) {
        if (block.timestamp >= deadline) {
            return 0;
        } else {
            return deadline - block.timestamp;
        }
    }
    // Add the `receive()` special function that receives eth and calls stake()
    receive() external payable {
        stake();
    }

    //NOTE: checkpoint 4
    modifier notCompleted() {
        bool completed = exampleExternalContract.completed();
        require(!completed, "Project is already completed!");
        _;
    }
}
