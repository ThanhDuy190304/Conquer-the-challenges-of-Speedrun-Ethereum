pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    YourToken public yourToken;
    //NOTE: Checkpoint 1
    uint256 public constant tokensPerEth = 100;

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    // NOTE: Checkpoint 2 - create a payable buyTokens() function:
    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);
    function buyTokens() public payable {
        uint256 amountToBuy = msg.value * tokensPerEth;

        uint256 vendorBalance = yourToken.balanceOf(address(this));
        require(vendorBalance >= amountToBuy, "Vendor has insufficient tokens");

        yourToken.transfer(msg.sender, amountToBuy);
        emit BuyTokens(msg.sender, msg.value, amountToBuy);
    }
    // NOTE: Checkpoint 2 - create a withdraw() function that lets the owner withdraw ETH
    function withdraw() public onlyOwner {
        uint256 ownerBalance = address(this).balance;
        require(ownerBalance > 0, "No ETH to withdraw");

        (bool sent, ) = msg.sender.call{ value: ownerBalance }("");
        require(sent, "Failed to send ETH");
    }
    // NOTE: Checkpoint 3 - create a sellTokens(uint256 _amount) function:
    event SellTokens(address seller, uint256 amountOfTokens, uint256 amountOfETH);
    function sellTokens(uint256 amount) public {
        require(amount > 0, "Specify an amount of tokens greater than 0");

        uint256 ethAmountToTransfer = amount / tokensPerEth;
        require(address(this).balance >= ethAmountToTransfer, "Vendor has insufficient ETH");

        bool success = yourToken.transferFrom(msg.sender, address(this), amount);
        require(success, "TransferFrom failed");

        (bool sent, ) = msg.sender.call{ value: ethAmountToTransfer }("");
        require(sent, "Failed to send ETH");

        emit SellTokens(msg.sender, amount, ethAmountToTransfer);
    }
}
