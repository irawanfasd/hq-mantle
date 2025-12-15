// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {KYCRegistry} from "../src/KYCRegistry.sol";
import {IndonesiaPropertyToken} from "../src/IndonesiaPropertyToken.sol";

contract IndonesiaPropertyTokenTest is Test {
    KYCRegistry kycRegistry;
    IndonesiaPropertyToken token;

    // Accounts untuk simulasi
    address public constant ALICE = address(0xB0B); // KYCd & Valid
    address public constant BOB = address(0x420);   // KYCd & Blacklisted
    address public constant CHARLIE = address(0xCAFE); // Non-KYC

    uint256 public constant INITIAL_MINT_AMOUNT = 1000 ether;

    function setUp() public {
        // 1. Deploy KYC Registry
        kycRegistry = new KYCRegistry();
        
        // 2. Deploy Token
        token = new IndonesiaPropertyToken("Test Token", "TST", address(kycRegistry), "Test Address");

        // 3. Register Alice (VALID Investor)
        // Level 2 (Verified), valid 90 hari
        // msg.sender adalah pemilik kontrak
        kycRegistry.registerInvestor(ALICE, 2, "ID", 90);

        // 4. Register Bob (INVALID/Blacklisted Investor)
        kycRegistry.registerInvestor(BOB, 3, "MY", 365);
        kycRegistry.revokeInvestor(BOB); // Blacklist Bob

        // 5. Mint sejumlah token ke Alice
        token.mint(ALICE, INITIAL_MINT_AMOUNT);
        
        // Cek Balance awal
        assertEq(token.balanceOf(ALICE), INITIAL_MINT_AMOUNT, "Minting failed");
    }

    // --- TEST SCENARIOS ---

    function test_Transfer_Success_KYC_to_KYC() public {
        // 1. Register Charlie sebagai penerima valid
        kycRegistry.registerInvestor(CHARLIE, 1, "US", 100);

        // 2. Alice kirim ke Charlie
        vm.prank(ALICE);
        token.transfer(CHARLIE, 100 ether);

        assertEq(token.balanceOf(CHARLIE), 100 ether, "Transfer KYC to KYC should succeed");
    }

    function test_Transfer_Fail_Sender_Not_KYC() public {
        // Charlie belum terdaftar
        // Alice kirim ke Charlie (sukses karena Charlie sudah terdaftar di setUp)
        // Coba CHARLIE kirim ke ALICE (Charlie belum KYC di setUp)
        
        // Assert bahwa transfer dari Charlie (Non-KYC) akan gagal
        vm.prank(CHARLIE);
        vm.expectRevert("Sender is not KYC verified or Blacklisted");
        token.transfer(ALICE, 1 ether);
    }
    
    function test_Transfer_Fail_Receiver_Not_KYC() public {
        // Coba Alice (KYC) kirim ke BOB (Blacklisted)
        // Bob di-blacklist di setUp, jadi isVerified() akan return false
        
        vm.prank(ALICE);
        vm.expectRevert("Receiver is not KYC verified");
        token.transfer(BOB, 1 ether);
    }

    function test_Transfer_Fail_Expired_KYC() public {
        // Pindahkan waktu ke masa depan (setelah 90 hari + buffer)
        uint256 SECONDS_IN_91_DAYS = 91 days; 
        vm.warp(block.timestamp + SECONDS_IN_91_DAYS); 

        // Transfer dari Alice akan gagal karena KYC-nya sudah kadaluarsa
        vm.prank(ALICE);
        vm.expectRevert("Sender is not KYC verified or Blacklisted");
        token.transfer(CHARLIE, 1 ether);
    }
}