// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title MyToken
 * @author Nexora
 * @notice A standard ERC-20 token with owner-only minting and public burning.
 * @dev Built on OpenZeppelin's audited ERC20, ERC20Burnable and Ownable
 *      implementations. The constructor mints the entire initial supply to the
 *      deployer, who also becomes the contract owner.
 */
contract MyToken is ERC20, ERC20Burnable, Ownable {
    /// @notice Thrown when the requested initial supply is zero.
    error MyToken__InvalidInitialSupply();

    /// @notice Emitted when the owner mints new tokens.
    /// @param to The address that received the new tokens.
    /// @param amount The number of tokens minted, in the smallest unit (18 decimals).
    event TokensMinted(address indexed to, uint256 amount);

    /**
     * @notice Deploys the token and mints the initial supply to `initialOwner`.
     * @param initialOwner The address that owns the contract and receives the initial supply.
     * @param initialSupply The initial supply, expressed in whole tokens (18 decimals are added).
     */
    constructor(address initialOwner, uint256 initialSupply) ERC20("Nexora Token", "NXR") Ownable(initialOwner) {
        if (initialSupply == 0) revert MyToken__InvalidInitialSupply();

        uint256 supplyWithDecimals = initialSupply * 10 ** decimals();
        _mint(initialOwner, supplyWithDecimals);

        emit TokensMinted(initialOwner, supplyWithDecimals);
    }

    /**
     * @notice Creates new tokens. Only the contract owner can call this.
     * @dev Restricted with `onlyOwner`. Solidity 0.8+ reverts on overflow, so the
     *      total supply can never wrap around.
     * @param to The address that receives the new tokens.
     * @param amount The number of tokens to mint, in the smallest unit (18 decimals).
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);

        emit TokensMinted(to, amount);
    }

    /**
     * @notice Burns `amount` tokens from the caller's balance.
     * @dev Inherited from ERC20Burnable. No access control is needed because a
     *      holder can only burn their own tokens.
     * @param amount The number of tokens to burn, in the smallest unit (18 decimals).
     */
    function burn(uint256 amount) public override {
        super.burn(amount);
    }

    /**
     * @notice Burns `amount` tokens from `account`, using the caller's allowance.
     * @dev Inherited from ERC20Burnable. The allowance is decreased first, so a
     *      reentrant call cannot spend the same allowance twice.
     * @param account The account whose tokens are burned.
     * @param amount The number of tokens to burn, in the smallest unit (18 decimals).
     */
    function burnFrom(address account, uint256 amount) public override {
        super.burnFrom(account, amount);
    }
}
