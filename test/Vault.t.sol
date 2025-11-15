// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {ERC20} from "openzeppelin-contracts/contracts/token/ERC20/ERC20.sol";
import {Vault} from "../src/Vault.sol";

contract MockERC20 is ERC20 {
  constructor() ERC20("MockERC20", "MOCK") {}

  function mint(address to, uint256 amount) external {
    _mint(to, amount);
  }
}

contract VaultTest is Test {
  Vault public vault;
  MockERC20 public mockERC20;

  address public user1;
  address public user2;

  function setUp() public {
    mockERC20 = new MockERC20();
    vault = new Vault(address(mockERC20));

    user1 = makeAddr("user1");
    user2 = makeAddr("user2");

    mockERC20.mint(user1, 1 ether);
    mockERC20.mint(user2, 1 ether);
  }

  function test_Deposit2() public {
    vm.startPrank(user1);
    mockERC20.approve(address(vault), 1 ether);
    vault.deposit(1 ether);
    vm.stopPrank();

    assertEq(vault.balanceOf(user1), 1 ether);
    assertEq(mockERC20.balanceOf(address(vault)), 1 ether);
  }

  function test_withdraw() public {
    vm.startPrank(user1);
    mockERC20.approve(address(vault), 1 ether);
    vault.deposit(1 ether);
    vault.withdraw(1 ether);
    vm.stopPrank();

    assertEq(vault.totalSupply(), 0);
    assertEq(mockERC20.balanceOf(address(vault)), 0);
  }
}
