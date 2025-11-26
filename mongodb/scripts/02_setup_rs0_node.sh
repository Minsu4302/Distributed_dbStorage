#!/usr/bin/env bash
set -e

echo "[+] Creating data and log directories for rs0..."
sudo mkdir -p /data/rs0 /var/log/mongodb
sudo chown -R mongodb:mongodb /data/rs0 /var/log/mongodb

echo "[+] Writing /etc/mongod-rs0.conf ..."
sudo tee /etc/mongod-rs0.conf >/dev/null << 'EOF'
systemLog:
  destination: file
  path: /var/log/mongodb/mongod-rs0.log
  logAppend: true

storage:
  dbPath: /data/rs0

net:
  port: 27017
  bindIp: 0.0.0.0

replication:
  replSetName: rs0
EOF

echo "[+] Creating systemd unit /etc/systemd/system/mongod-rs0.service ..."
sudo tee /etc/systemd/system/mongod-rs0.service >/dev/null << 'EOF'
[Unit]
Description=MongoDB ReplicaSet rs0
After=network.target

[Service]
User=mongodb
Group=mongodb
ExecStart=/usr/bin/mongod --config /etc/mongod-rs0.conf
Restart=on-failure
LimitNOFILE=64000

[Install]
WantedBy=multi-user.target
EOF

echo "[+] Reloading systemd and starting mongod-rs0..."
sudo systemctl daemon-reload
sudo systemctl enable mongod-rs0
sudo systemctl start mongod-rs0

echo "[+] Status:"
sudo systemctl --no-pager --full status mongod-rs0 || true
