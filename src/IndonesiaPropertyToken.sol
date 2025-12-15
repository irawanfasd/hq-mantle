// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

// Interface untuk berinteraksi dengan KYCRegistry
interface IKYCRegistry {
    function isVerified(address _investor) external view returns (bool);
}

contract IndonesiaPropertyToken is ERC20, Ownable {
    
    IKYCRegistry public kycRegistry;

    string public propertyPhysicalAddress; // Alamat fisik properti
    string public legalDocumentHash;       // Hash dokumen legal/sertifikat

    event KYCRegistryUpdated(address indexed oldRegistry, address indexed newRegistry);
    event TokensSeized(address indexed from, address indexed to, uint256 amount, string reason);

    constructor(
        string memory _name, 
        string memory _symbol, 
        address _registryAddress,
        string memory _physicalAddress
    ) ERC20(_name, _symbol) Ownable(msg.sender) {
        require(_registryAddress != address(0), "Registry address cannot be zero");
        kycRegistry = IKYCRegistry(_registryAddress);
        propertyPhysicalAddress = _physicalAddress;
    }

    /**
     * @dev Fungsi Minting: Hanya Admin dan hanya ke alamat yang sudah KYC.
     */
    function mint(address to, uint256 amount) external onlyOwner {
        require(kycRegistry.isVerified(to), "Recipient is not KYC verified");
        _mint(to, amount);
    }

    /**
     * @dev CORE COMPLIANCE LOGIC (Override ERC-20 _update)
     * Dipanggil setiap kali transfer, mint, atau burn terjadi.
     */
    function _update(address from, address to, uint256 value) internal override {
        // Panggil logika update bawaan ERC20
        super._update(from, to, value);

        // Abaikan jika Minting (from == 0) atau Burning (to == 0)
        // Cek hanya jika ada transfer antar wallet.
        if (from == address(0) || to == address(0)) {
            // Jika Minting (from == 0), pastikan penerima valid (ini sudah dicek di fungsi mint())
            if (from == address(0)) {
                 require(kycRegistry.isVerified(to), "Mint to unverified address blocked");
            }
            return;
        }

        // Cek Pengirim: Harus valid (KYC > 0, tidak expired, tidak di-blacklist)
        bool isSenderVerified = kycRegistry.isVerified(from);
        require(isSenderVerified, "Sender is not KYC verified or Blacklisted");

        // Cek Penerima: Harus valid
        bool isReceiverVerified = kycRegistry.isVerified(to);
        require(isReceiverVerified, "Receiver is not KYC verified");
    }

    /**
     * @dev RWA Specific: Forced Transfer / Seize (Admin Only)
     * Digunakan untuk kepatuhan hukum (misal: penyitaan aset).
     */
    function adminSeizeTokens(address from, address to, uint256 amount, string memory reason) external onlyOwner {
        // Transfer paksa
        _transfer(from, to, amount);
        
        emit TokensSeized(from, to, amount, reason);
    }
}