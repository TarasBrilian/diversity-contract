// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {SupplyLogic} from "./logic/SupplyLogic.sol";

contract MockYeiFinance {
    SupplyLogic public supplyLogic;
    
    // Events
    event Supply(
        address indexed asset,
        address indexed user,
        address indexed onBehalfOf,
        uint256 amount,
        uint16 referralCode
    );

    constructor() {
        supplyLogic = new SupplyLogic();
    }

    /**
     * @dev Supplies an `amount` of underlying asset into the reserve
     * @param asset The address of the underlying asset to supply
     * @param amount The amount to be supplied
     * @param onBehalfOf The address that will receive the aTokens
     * @param referralCode Code used to register the integrator originating the operation
     */
    function supply(
        address asset,
        uint256 amount,
        address onBehalfOf,
        uint16 referralCode
    ) external {
        // Call the simplified supply logic
        supplyLogic.supply(asset, amount, onBehalfOf);
        
        emit Supply(asset, msg.sender, onBehalfOf, amount, referralCode);
    }

    /**
     * @dev Initialize a reserve with aToken
     * @param asset The address of the underlying asset
     * @param aTokenAddress The address of the aToken
     */
    function initReserve(
        address asset,
        address aTokenAddress
    ) external {
        supplyLogic.initReserve(asset, aTokenAddress);
    }

    /**
     * @dev Get reserve data for an asset
     * @param asset The address of the underlying asset
     */
    function getReserveData(address asset) 
        external 
        view 
        returns (SupplyLogic.ReserveData memory) 
    {
        return supplyLogic.getReserveData(asset);
    }

    /**
     * @dev Get user's supply balance
     * @param asset The address of the underlying asset
     * @param user The address of the user
     */
    function getUserSupplyBalance(address asset, address user) 
        external 
        view 
        returns (uint256) 
    {
        return supplyLogic.getUserSupplyBalance(asset, user);
    }

    /**
     * @dev Get total supplied amount for an asset
     * @param asset The address of the underlying asset
     */
    function getTotalSupplied(address asset) 
        external 
        view 
        returns (uint256) 
    {
        return supplyLogic.totalSupplied(asset);
    }
}