// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract AToken is ERC20 {
    address public immutable UNDERLYING_ASSET;
    address public supplyLogic;

    modifier onlySupplyLogic() {
        require(msg.sender == supplyLogic, "Only supply logic can call");
        _;
    }

    constructor(
        string memory name,
        string memory symbol,
        address underlyingAsset,
        address _supplyLogic
    ) ERC20(name, symbol) {
        UNDERLYING_ASSET = underlyingAsset;
        supplyLogic = _supplyLogic;
    }

    function mint(address user, uint256 amount) 
        external 
        onlySupplyLogic 
        returns (bool) 
    {
        _mint(user, amount);
        return balanceOf(user) == amount; // Simple first supply check
    }

    function burn(address user, uint256 amount) 
        external 
        onlySupplyLogic 
        returns (uint256) 
    {
        _burn(user, amount);
        return amount;
    }

    // Allow users to check their underlying balance
    function balanceOfUnderlying(address user) external view returns (uint256) {
        return balanceOf(user); // 1:1 ratio for simplicity
    }

    // Get underlying asset
    function getUnderlying() external view returns (address) {
        return UNDERLYING_ASSET;
    }
}