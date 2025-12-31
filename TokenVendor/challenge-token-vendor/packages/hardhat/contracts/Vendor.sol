pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading
// SPDX-License-Identifier: MIT

import "@openzeppelin/contracts/access/Ownable.sol";
import "./YourToken.sol";

contract Vendor is Ownable {
    // Price variable
    uint256 public constant tokensPerEth = 100;

    // Events
    event BuyTokens(address buyer, uint256 amountOfETH, uint256 amountOfTokens);

    event SellTokens(address seller, uint256  amountOfTokens, uint256 amountOfETH);


    YourToken public yourToken;

    constructor(address tokenAddress) Ownable(msg.sender) {
        yourToken = YourToken(tokenAddress);
    }

    // ToDo: create a payable buyTokens() function:
    function buyTokens() public payable 
    {
        require(msg.value > 0, "ETH amount to buy must be greater than 0");

        uint256 vendorBalance = yourToken.balanceOf(address(this));
        require(vendorBalance > tokensPerEth * msg.value, "This vendor does not have enough tokens to sell");

        bool isSucceeded = yourToken.transfer(msg.sender, tokensPerEth * msg.value);
        require(isSucceeded, "buyTokens - Transfer failed");

        emit BuyTokens(msg.sender, msg.value, tokensPerEth * msg.value);
    }

    // ToDo: create a withdraw() function that lets the owner withdraw ETH
    function withdraw() public onlyOwner()
    {
        uint256 vendorBalance = address(this).balance; // Gets the ETH
        require(vendorBalance > 0, "This vendor has no ETH left");

        address owner = msg.sender;
        (bool isSucceeded, ) = owner.call{value: vendorBalance}("");
        require(isSucceeded, "withdraw failed");
    }

    // ToDo: create a sellTokens(uint256 _amount) function:
    function sellTokens(uint256 _amount) public
    {
        // Validate the amount
        require(_amount > 0, "The amount to sell must be greater than 0");

        // Validate if the user really enough tokens to sell
        address user = msg.sender;
        uint256 tokensUserBalance = yourToken.balanceOf(user);
        require(tokensUserBalance >= _amount, "User does not have enough tokens to sell");

        // Validate if the vendor is able to buy the tokens
        uint256 ethAmount = _amount / tokensPerEth;
        uint256 ethBalance = address(this).balance; // Gets the ETH balance
        require(ethBalance >= ethAmount, "Vendor does not have enough ETH to pay");

        // Transfer phase
        bool isSucceeded = yourToken.transferFrom(msg.sender, address(this), ethAmount * tokensPerEth); // Tokens to vendor
        require(isSucceeded, "sellTokens - Transfer tokens to vendor failed");

        (isSucceeded, ) = user.call{value: ethAmount}(""); // ETH to user
        require(isSucceeded, "sellTokens - Transfer ETH to user failed");

        emit SellTokens(msg.sender, ethAmount, ethAmount * tokensPerEth);
    }
}
