<<<<<<< HEAD
### 📄 File: `README.md`

````markdown
# 🏠 Indonesia Property Token (RWA) on Mantle Network

> **Real World Asset (RWA) Tokenization Platform compliant with OJK Principles.**

Aplikasi terdesentralisasi (DApp) ini mengimplementasikan konsep RWA (Real World Assets) di Mantle Network, memungkinkan kepemilikan fraksional properti di Indonesia dengan mengutamakan kepatuhan regulasi (compliance) melalui mekanisme KYC/AML on-chain.

## 🌟 Fitur Utama

* **Compliant Transfer:** Setiap transaksi token (transfer) di-hook dan divalidasi oleh `KYCRegistry`. Transfer hanya diizinkan antara investor yang sudah terverifikasi, tidak di-blacklist, dan KYC-nya belum kadaluarsa.
* **Fractional Ownership (ERC-20):** Tokenisasi aset properti menjadi unit yang dapat diperdagangkan (mulai dari nilai kecil).
* **Regulatory Safety:** Dilengkapi fungsi `adminSeizeTokens` untuk memindahkan token secara paksa oleh administrator (pemilik kontrak) dalam kasus kepatuhan hukum atau AML.
* **Transparency:** Semua data kepemilikan dan status verifikasi tercatat secara transparan di *public ledger* Mantle.

## 🏗 Arsitektur Smart Contract

Proyek ini terdiri dari dua kontrak utama yang saling berinteraksi:

| Kontrak | Lokasi | Fungsi Utama |
| :--- | :--- | :--- |
| `KYCRegistry.sol` | `src/` | Mengelola *whitelist* dan status verifikasi investor (level, masa berlaku, blacklist). Menyediakan fungsi `isVerified(address)` yang menjadi gerbang compliance. |
| `IndonesiaPropertyToken.sol` | `src/` | Token ERC-20 yang mewakili unit properti. Meng-*override* fungsi `_update` untuk memanggil `KYCRegistry` pada setiap transfer. |



## 🛠 Tech Stack

Proyek ini dibangun menggunakan **Foundry**, *toolchain* modern yang berfokus pada pengembang Solidity.

* **Compiler:** Solc ^0.8.20
* **Testing & Development:** Forge, Cast, & Chisel
* **Dependencies:** OpenZeppelin Contracts

## 🚀 Cara Instalasi & Penggunaan

### 1. Prasyarat

Pastikan Anda telah menginstal Foundry (Forge & Cast) dan Node.js.

```bash
# Instal Foundry (jika belum)
curl -L [https://foundry.sh](https://foundry.sh) | bash
foundryup
````

### 2\. Setup Proyek

```bash
# Clone repository
git clone [https://github.com/USERNAME_ANDA/indonesia-property-token.git](https://github.com/USERNAME_ANDA/indonesia-property-token.git)
cd indonesia-property-token

# Install dependencies (OpenZeppelin)
forge install OpenZeppelin/openzeppelin-contracts --no-commit

# Setup Private Key (Buat file .env atau set Environment Variable)
# Contoh: export PRIVATE_KEY=0x...
# Contoh: export MANTLE_RPC_URL=[https://rpc.testnet.mantle.xyz/](https://rpc.testnet.mantle.xyz/)
```

### 3\. Pengujian (Testing)

Semua skenario compliance (transfer antar KYC, gagal transfer ke Non-KYC, expired KYC) diuji menggunakan **Forge Test** (`test/IndonesiaPropertyToken.t.sol`).

```bash
forge test -vvv
```

### 4\. Deployment

Script deployment menggunakan Solidity (`script/Deploy.s.sol`) akan mendeploy `KYCRegistry` dan `IndonesiaPropertyToken`, lalu secara otomatis mendaftarkan akun deployer ke dalam registry (Level 3 - Accredited) agar dapat melakukan minting awal.

```bash
# Jalankan deployment ke jaringan Mantle Testnet
# Pastikan PRIVATE_KEY dan MANTLE_RPC_URL sudah diset di terminal Anda
forge script script/Deploy.s.sol \
    --rpc-url $MANTLE_RPC_URL \
    --broadcast \
    --verify 
```

## 📄 Lisensi

Proyek ini dilisensikan di bawah **MIT License**.

```
=======
# hq-mantle
>>>>>>> 12f9dfabc503616477edcd836d06d20af5e2879d
