// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract KYCRegistry is Ownable {
    
    // Struktur data untuk investor
    struct Investor {
        uint8 kycLevel;      // Level 0-3
        string country;      // Negara asal
        uint256 expiryDate;  // Timestamp kapan KYC kadaluarsa
        bool isBlacklisted;  // Status blacklist
    }

    // Mapping address wallet ke data Investor
    mapping(address => Investor) public investors;

    // Events untuk tracking on-chain
    event InvestorRegistered(address indexed investor, uint8 level, string country, uint256 validUntil);
    event InvestorRevoked(address indexed investor);

    // Definisi Level KYC
    uint8 constant LEVEL_NONE = 0;
    uint8 constant LEVEL_ACCREDITED = 3;

    constructor() Ownable(msg.sender) {}

    /**
     * @dev Mendaftarkan atau memperbarui data investor (Hanya Admin)
     */
    function registerInvestor(
        address _investor, 
        uint8 _level, 
        string memory _country, 
        uint256 _validDays
    ) external onlyOwner {
        require(_investor != address(0), "Invalid address");
        require(_level <= LEVEL_ACCREDITED, "Invalid KYC level");

        // Menghitung waktu kadaluarsa: Waktu sekarang + (jumlah hari * detik dalam sehari)
        uint256 expiry = block.timestamp + (_validDays * 1 days);

        investors[_investor] = Investor({
            kycLevel: _level,
            country: _country,
            expiryDate: expiry,
            isBlacklisted: false
        });

        emit InvestorRegistered(_investor, _level, _country, expiry);
    }

    /**
     * @dev Mengecek status verifikasi investor (Dipanggil oleh Token Contract)
     * Return true jika Level > 0, tidak expired, dan tidak di-blacklist
     */
    function isVerified(address _investor) external view returns (bool) {
        Investor memory data = investors[_investor];

        // Cek 1: Level tidak nol
        if (data.kycLevel == LEVEL_NONE) return false;
        
        // Cek 2: Apakah sudah expired?
        if (block.timestamp > data.expiryDate) return false;

        // Cek 3: Apakah di-blacklist?
        if (data.isBlacklisted) return false;

        return true;
    }

    /**
     * @dev Mencabut akses investor (Blacklist)
     */
    function revokeInvestor(address _investor) external onlyOwner {
        require(investors[_investor].kycLevel != LEVEL_NONE, "Investor not found");
        
        investors[_investor].isBlacklisted = true;
        investors[_investor].kycLevel = LEVEL_NONE; // Reset level ke 0
        
        emit InvestorRevoked(_investor);
    }
}