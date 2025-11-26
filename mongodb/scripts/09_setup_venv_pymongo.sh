#!/usr/bin/env bash
set -e

echo "[+] Installing Python venv tools..."
sudo apt-get update
sudo apt-get install -y python3-venv python3-full

echo "[+] Creating virtualenv at ~/venv-mongo ..."
python3 -m venv ~/venv-mongo

echo "[+] Activating venv and installing pymongo..."
source ~/venv-mongo/bin/activate
pip install "pymongo==4.10.1"
deactivate

echo "[+] venv-mongo + pymongo installation complete."
echo "    To use: source ~/venv-mongo/bin/activate"
