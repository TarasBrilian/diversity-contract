// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {MockYeiFinance} from "../src/mocks/yei-finance/MockYeiFinance.sol";
import {AToken} from "../src/mocks/tokens/aToken.sol";
import {SupplyLogic} from "../src/mocks/yei-finance/logic/SupplyLogic.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

// Mock ERC20 token for testing
contract MockERC20 is ERC20 {
    constructor(
        string memory name,
        string memory symbol,
        uint8 decimals
    ) ERC20(name, symbol) {
        _mint(msg.sender, 1000000 * 10**decimals);
    }

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract SupplyLogicTest is Test {
    MockYeiFinance public yeiFinance;
    MockERC20 public usdc;
    AToken public aUsdc;
    
    address public user1 = makeAddr("user1");
    address public user2 = makeAddr("user2");
    
    uint256 constant SUPPLY_AMOUNT = 1000e6; // 1000 USDC

    function setUp() public {
        // Deploy contracts
        yeiFinance = new MockYeiFinance();
        usdc = new MockERC20("USD Coin", "USDC", 6);
        
        // Deploy aToken with supply logic address
        aUsdc = new AToken(
            "Yei USDC",
            "aUSDC",
            address(usdc),
            address(yeiFinance.supplyLogic())
        );
        
        // Initialize reserve
        yeiFinance.initReserve(address(usdc), address(aUsdc));
        
        // Give users some USDC
        usdc.mint(user1, 10000e6);
        usdc.mint(user2, 10000e6);
        
        // Give users allowances - approve MockYeiFinance since it's the one calling transferFrom
        vm.prank(user1);
        usdc.approve(address(yeiFinance), type(uint256).max);

        vm.prank(user2);
        usdc.approve(address(yeiFinance.supplyLogic()), type(uint256).max);
    }

    function test_InitReserve() public view {
        SupplyLogic.ReserveData memory reserveData = yeiFinance.getReserveData(address(usdc));
        
        assertEq(reserveData.aTokenAddress, address(aUsdc));
        assertEq(reserveData.liquidityIndex, 1e18);
        assertTrue(reserveData.isActive);
    }

    function test_Supply_Success() public {
        uint256 userBalanceBefore = usdc.balanceOf(user1);
        uint256 aTokenBalanceBefore = aUsdc.balanceOf(user1);

        vm.prank(user1);
        usdc.approve(address(yeiFinance), type(uint256).max);
        yeiFinance.supply(address(usdc), SUPPLY_AMOUNT, user1, 0);

        // Check balances
        assertEq(usdc.balanceOf(user1), userBalanceBefore - SUPPLY_AMOUNT);
        assertEq(aUsdc.balanceOf(user1), aTokenBalanceBefore + SUPPLY_AMOUNT);
        assertEq(yeiFinance.getTotalSupplied(address(usdc)), SUPPLY_AMOUNT);
        assertEq(yeiFinance.getUserSupplyBalance(address(usdc), user1), SUPPLY_AMOUNT);
    }
}