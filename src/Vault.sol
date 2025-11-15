// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {console} from "forge-std/Test.sol";
import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import {Ownable} from "openzeppelin-contracts/contracts/access/Ownable.sol";

contract Vault is ERC20, Ownable {
  IERC20 public assetToken;

  error AmountCannotBeZero();

  event Deposit(address indexed sender, uint256 amount, uint256 shares);

  event Withdraw(address indexed sender, uint256 amount, uint256 shares);

  constructor(address _assetToken) ERC20("Vault", "VAULT") Ownable(msg.sender) {
    assetToken = IERC20(_assetToken);
  }

  function deposit(uint256 amount) public {
    if (amount == 0) revert AmountCannotBeZero();

    uint256 shares = 0;
    uint256 totalAssets = assetToken.balanceOf(address(this));

    if (totalSupply() == 0) {
      shares = amount;
    } else {
      shares = amount * totalSupply() / totalAssets;
    }

    console.log("this address", address(this));
    _mint(msg.sender, shares);

    bool success = assetToken.transferFrom(msg.sender, address(this), amount);
    require(success, "Vault: transferFrom deposit failed");

    emit Deposit(msg.sender, amount, shares);
  }

  function withdraw(uint256 shares) external {
    uint256 totalAssets = assetToken.balanceOf(address(this));
    uint256 amount = (shares * totalAssets) / totalSupply();

    _burn(msg.sender, shares);

    bool success = assetToken.transfer(msg.sender, amount);
    require(success, "Vault: transfer withdraw failed");

    emit Withdraw(msg.sender, amount, shares);
  }

  function distributeYield(uint256 amount) external onlyOwner {
    bool success = assetToken.transferFrom(msg.sender, address(this), amount);
    require(success, "Vault: transferFrom distributeYield failed");
  }
}
