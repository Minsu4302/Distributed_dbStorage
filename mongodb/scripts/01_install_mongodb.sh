#!/usr/bin/env bash
set -e

echo "[+] Updating APT and installing prerequisites..."
sudo apt-get update
sudo apt-get install -y gnupg curl ca-certificates lsb-release

echo "[+] Adding MongoDB 7.0 APT repo..."
curl -fsSL https://pgp.mongodb.com/server-7.0.asc | \
  sudo gpg -o /usr/share/keyrings/mongodb-server-7.0.gpg --dearmor

# Ubuntu 24.04(noble)도 jammy 레포 사용 가능
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | \
  sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list

echo "[+] Installing MongoDB and mongosh..."
sudo apt-get update
sudo apt-get install -y mongodb-org mongodb-mongosh

echo "[+] Stopping and disabling default mongod service..."
sudo systemctl stop mongod || true
sudo systemctl disable mongod || true

echo "[+] Done: MongoDB base installation complete."
