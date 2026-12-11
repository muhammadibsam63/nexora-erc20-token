// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {MyToken} from "../src/MyToken.sol";

/**
 * @title DeployMyToken
 * @notice Deploys MyToken to a local Anvil node or to Ethereum Sepolia.
 * @dev Required environment variables:
 *      - PRIVATE_KEY: the deployer's private key (never commit it).
 *      - INITIAL_SUPPLY: the initial supply in whole tokens (default: 1,000,000).
 *      - INITIAL_OWNER: optional owner address (default: the deployer).
 *
 *      Usage:
 *        Local:   forge script script/DeployMyToken.s.sol --rpc-url local --broadcast
 *        Sepolia: forge script script/DeployMyToken.s.sol --rpc-url sepolia --broadcast --verify
 */
contract DeployMyToken is Script {
    uint256 internal constant DEFAULT_INITIAL_SUPPLY = 1_000_000;

    function run() external returns (MyToken token) {
        uint256 privateKey = vm.envUint("PRIVATE_KEY");
        uint256 initialSupply = vm.envOr("INITIAL_SUPPLY", DEFAULT_INITIAL_SUPPLY);
        address deployer = vm.addr(privateKey);
        address initialOwner = vm.envOr("INITIAL_OWNER", deployer);

        vm.startBroadcast(privateKey);

        token = new MyToken(initialOwner, initialSupply);

        vm.stopBroadcast();

        console.log("Nexora Token (NXR) deployed at:", address(token));
        console.log("Initial owner:", initialOwner);
        console.log("Total supply (wei):", token.totalSupply());
    }
}
