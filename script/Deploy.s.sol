// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {KYCRegistry} from "../src/KYCRegistry.sol";
import {IndonesiaPropertyToken} from "../src/IndonesiaPropertyToken.sol";

contract DeployScript is Script {
    address constant DEPLOYER_ADDRESS = 0x...; // Ganti dengan alamat deployer Anda

    function run() external returns (address, address) {
        vm.startBroadcast();

        // 1. Deploy KYC Registry
        KYCRegistry kycRegistry = new KYCRegistry();
        address kycAddress = address(kycRegistry);
        console.log("KYCRegistry deployed to: %s", kycAddress);

        // 2. Register Deployer (Admin) as Valid Investor (Level 3, valid 365 hari)
        // Ini penting agar admin bisa melakukan minting.
        kycRegistry.registerInvestor(msg.sender, 3, "ID", 365);
        console.log("Admin registered in KYC Registry.");

        // 3. Deploy Property Token
        // Ganti dengan detail properti yang sesuai
        IndonesiaPropertyToken token = new IndonesiaPropertyToken(
            "Villa Bali Resort",
            "VBR-001",
            kycAddress,
            "Jl. Melasti No. 1, Ungasan, Bali"
        );
        address tokenAddress = address(token);
        console.log("IndonesiaPropertyToken deployed to: %s", tokenAddress);

        vm.stopBroadcast();
        
        return (kycAddress, tokenAddress);
    }
}