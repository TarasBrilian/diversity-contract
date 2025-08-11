// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

interface ISimpleAToken {
    function mint(address user, uint256 amount) external returns (bool);
    function balanceOf(address user) external view returns (uint256);
}

contract SupplyLogic {
    using SafeERC20 for IERC20;

    struct ReserveData {
        address aTokenAddress;
        uint128 liquidityIndex;
        bool isActive;
    }

    struct SupplyParams {
        address asset;
        uint256 amount;
        address onBehalfOf;
    }

    // Storage
    mapping(address => ReserveData) public reserves;
    mapping(address => uint256) public totalSupplied;

    // Events
    event Supply(
        address indexed asset,
        address indexed user,
        address indexed onBehalfOf,
        uint256 amount
    );

    // Initialize a reserve (for setup)
    function initReserve(
        address asset,
        address aTokenAddress
    ) external {
        reserves[asset] = ReserveData({
            aTokenAddress: aTokenAddress,
            liquidityIndex: 1e18, // Starting index
            isActive: true
        });
    }

    function supply(
        address asset,
        uint256 amount,
        address onBehalfOf
    ) external {
        require(amount > 0, "Amount must be greater than 0");
        require(reserves[asset].isActive, "Reserve not active");
        require(onBehalfOf != address(0), "Invalid onBehalfOf address");

        ReserveData memory reserve = reserves[asset];

        // Transfer tokens from user to aToken contract
        IERC20(asset).safeTransferFrom(
            msg.sender,
            reserve.aTokenAddress,
            amount
        );

        // Mint aTokens to user
        ISimpleAToken(reserve.aTokenAddress).mint(onBehalfOf, amount);

        // Update total supplied
        totalSupplied[asset] += amount;

        emit Supply(asset, msg.sender, onBehalfOf, amount);
    }

    function getReserveData(address asset) 
        external 
        view 
        returns (ReserveData memory) 
    {
        return reserves[asset];
    }

    function getUserSupplyBalance(address asset, address user) 
        external 
        view 
        returns (uint256) 
    {
        return ISimpleAToken(reserves[asset].aTokenAddress).balanceOf(user);
    }
}